# Fragrance Batch Record Integration — Technical Blueprint

**Boomi AtomSphere → CARA v5 | IFRA 49th Amendment Compliant | 21 CFR Part 11 Ready**

---

## 1. System Overview

### What This Does

A mid-market fragrance manufacturer currently runs batch documentation on paper batch cards and Excel. Every raw material receipt requires manual CoA review. Every batch compounding step is logged by hand. When a brand customer audits, the QA manager spends two weeks assembling evidence. When IFRA issues an amendment, nobody knows which formulas are impacted until someone manually cross-references a spreadsheet.

This integration replaces all of that with a single automated pipeline:

1. **Ingest** — Supplier CoAs, LIMS QC results, MES compounding steps, SAP material data, and filling-line lot codes are pulled into Boomi via API connectors and file watchers.
2. **Validate** — Boomi validates every raw material against IFRA category limits, checks lot numbers against SAP Material Master, and flags any CoA gaps.
3. **Assemble** — Validated data is transformed into a canonical CARA batch record JSON and written to CARA v5's content repository.
4. **Sign** — CARA's workflow engine routes the batch record for e-signature (QA → Production Supervisor → Release).
5. **Seal** — Once signed, the record is immutable. The audit trail captures every action with timestamp and attribution. Elasticsearch makes the entire evidence package sub-second searchable.
6. **Export** — At customer audit time, a single click exports the complete evidence package: batch record, all CoAs, IFRA compliance matrix, e-signature chain, and audit log.

### Who This Is For

- **Contract manufacturers** making fragrances for 10–50 brand customers.
- **Mid-market fragrance houses** running on SAP or similar ERP with no document governance layer.
- **Indie/niche fragrance brands** scaling from manual to auditable manufacturing.

### Architecture at a Glance

```
[Supplier CoA] ─┐
[LIMS QC]      ─┤
[MES Batch]    ─┼──→ [Boomi AtomSphere] ──→ [CARA v5]
[ERP · SAP]    ─┤         │                    ├─ Content Repository
[Filling Line] ─┘         │                    ├─ Workflow Engine
                          │                    ├─ e-Signature (21 CFR Part 11)
                          ▼                    ├─ Audit Trail
                     [Exception Queue]         ├─ Elasticsearch 8.9
                                               └─ Evidence Package Export
```

---

## 2. Boomi Integration Design

### 2.1 Connectors & Endpoints

| Source System | Boomi Connector | Protocol | Data Format | Polling |
|---|---|---|---|---|
| Supplier CoA Portal | Disk/FTP Connector | SFTP / API | PDF + XML metadata | File watcher, 5-min poll |
| LIMS (LabVantage / STARLIMS) | Database / REST | JDBC / HTTPS | JSON / XML | Event-driven |
| MES (Rockwell / Wonderware) | REST / OData | HTTPS | JSON | 5-min poll |
| SAP ECC / S/4HANA | SAP BAPI / RFC | RFC / HTTPS | IDoc / BAPI XML | 15-min poll |
| Filling Line PLC | Disk / MQTT | File drop / MQTT | CSV | Batch-complete trigger |

### 2.2 Master Data Hub — Golden Record for Materials

Every raw material gets a single "Golden Record" in Boomi MDH:

```
Golden Record: Raw Material
├── Material ID (SAP Material Master)
├── INCI Name
├── CAS Number
├── Supplier ID + Supplier Lot
├── IFRA Category (1–11, plus sub-categories)
├── IFRA Concentration Limit (%)
├── Allergen Declaration (EU 1223/2009 Annex III)
├── COA Requirements (GC-MS, Density, Refractive Index, Odour)
└── Status: Active / Quarantined / Obsolete
```

When IFRA issues an amendment, a single MDH update cascades to all downstream processes. No spreadsheet hunting.

### 2.3 Batch Record Pipeline Process

Boomi process shape sequence:

```
[Start: File/API Trigger]
        │
        ▼
[Shape 1: Connector Call]  — Pull raw data from source system
        │
        ▼
[Shape 2: Decision]  — Validate data completeness (CoA present? Lot number valid?)
        │
        ├── Fail ──→ [Shape 3: Exception Queue] ──→ Notify QA (email/Slack)
        │
        ▼ Pass
[Shape 4: Map]  — Transform source format → canonical CARA Batch Record JSON
        │
        ▼
[Shape 5: Business Rules]  — IFRA limit check against MDH golden record
        │
        ├── Exceeds Limit ──→ [Exception Queue: "IFRA VIOLATION — Linalool 5.2% exceeds IFRA Cat 4 limit 4.8%"]
        │
        ▼ Pass
[Shape 6: Map]  — Enrich with SAP data (cost center, GL account, inventory impact)
        │
        ▼
[Shape 7: Connector Call]  — POST to CARA v5 REST API (Content Repository)
        │
        ▼
[Shape 8: Message]  — Log completion to Boomi Process Reporting (Part 11 audit)
        │
        ▼
[End: Stop]
```

### 2.4 Message-Level Auditing (Part 11 Compliance)

Every Boomi process execution logs:
- Process ID + execution timestamp
- Source document hash (SHA-256) for non-repudiation
- Input and output payload checksums
- Any data transformation applied
- Success / failure / retry status

This is critical: the Boomi process log becomes part of the CARA evidence package. The FDA auditor (or brand customer auditor) can trace any batch record from CARA back to the original source system, with every transformation step documented and hashed.

---

## 3. CARA v5 Configuration

### 3.1 Taxonomy — Fragrance Batch Record Content Model

```
Taxonomy: Fragrance Manufacturing
├── Raw Materials
│   ├── Synthetics (Linalool, Hedione, Iso E Super, Galaxolide, etc.)
│   ├── Naturals (Jasmine Absolute, Patchouli Oil, Bergamot, etc.)
│   └── Captives (proprietary molecules)
├── Formulas
│   ├── Fragrance Oils (finished compound)
│   ├── Bases / Accords (intermediate blends)
│   └── Dilutions (DPG, TEC, IPM carriers)
├── Batch Records
│   ├── Compounding Batch (weighing, mixing, maceration)
│   ├── QC Batch (odour evaluation, density, refractive index, GC)
│   ├── Filling Batch (line assignment, lot codes, pallet IDs)
│   └── Finished Goods Release
├── Regulatory
│   ├── IFRA Certificates (per material, per supplier)
│   ├── Allergen Declarations (EU 1223/2009 Annex III)
│   ├── Safety Data Sheets (SDS)
│   └── Product Information Files (PIF)
└── Customer Audit Packages
    ├── Brand A — Q4 2025 Audit
    ├── Brand B — Annual Supplier Audit
    └── FDA — MoCRA Adverse Event Investigation
```

### 3.2 Contentless Objects (Phase 1 Go-Live)

CARA's "Contentless Objects" allow you to manage database records without files. Phase 1 uses this for:

- **RM-001 through RM-500**: Raw Material master records with IFRA limits, supplier info, and status — no PDFs yet.
- **BATCH-2025-0001 through BATCH-2025-0500**: Batch headers (formula ID, date, compounding vessel, operator) — created before the paper-to-digital migration.

This gives the manufacturer sub-second search over materials and batches from day one, before a single PDF is scanned.

### 3.3 Workflow — Batch Record Approval Chain

```
1. [Boomi POST] → Creates Batch Record in CARA (Status: DRAFT)
2. [CARA Workflow] → Assigns to QA Reviewer
3. [QA Reviewer] → Reviews CoAs, QC results, IFRA compliance → Approves or Rejects
4. [CARA Workflow] → Assigns to Production Supervisor
5. [Production Supervisor] → e-Signature (21 CFR Part 11 compliant)
6. [CARA Workflow] → Assigns to Release Manager
7. [Release Manager] → Final e-Signature → Status: RELEASED (immutable)
```

Each approval step generates an audit entry: who, when, what action, and (optionally) a reason comment. Once RELEASED, the batch record is immutable — no edits, no overwrites, no deletion.

### 3.4 Elasticsearch 8.9 — Sub-Second Evidence Retrieval

Search examples a QA manager runs daily:

| Query | Results |
|---|---|
| `batchId:BATCH-2025-0423` | Complete evidence package for batch 0423 |
| `material:Linalool AND supplier:Givaudan` | All batches using Givaudan-sourced Linalool (recall scenario) |
| `ifraExceeded:true AND date:[2025-01 TO 2025-06]` | All IFRA violations in H1 2025 |
| `customerAudit:BrandA AND status:RELEASED` | All released batches for Brand A audit |
| `missingCoA:true` | Batches with incomplete documentation |

### 3.5 Rendition Service — ADA & Audit-Ready PDFs

CARA's automated Rendition Service:
- Converts incoming CoA PDFs to PDF/UA (accessible format)
- Generates the "Audit Evidence Package" PDF: batch record + all CoAs + e-signature chain + audit log + IFRA compliance matrix
- Watermarks every page: "Audit Package — Batch BATCH-2025-0423 — Generated 2025-06-22 14:31 UTC"

---

## 4. Data Mapping — Source → Canonical → CARA

### 4.1 Supplier CoA → CARA Batch Record Metadata

| Source (CoA XML/PDF) | Boomi Transformation | CARA Field |
|---|---|---|
| `SupplierName` | MDH Lookup → Golden Record | `rawMaterial.supplier.name` |
| `SupplierLotNumber` | Direct map | `rawMaterial.lotNumber` |
| `CASNumber` | MDH Lookup | `rawMaterial.casNumber` |
| `INCI` | MDH Lookup | `rawMaterial.inciName` |
| `GC-MS Purity %` | Decimal, 2 places | `coa.gcmsPurity` |
| `Density (g/cm³)` | Decimal, 4 places | `coa.density` |
| `Refractive Index` | Decimal, 4 places | `coa.refractiveIndex` |
| `Odour Evaluation` | Pass / Fail / Conditional | `coa.odourResult` |
| `IFRA Certificate Ref` | String | `compliance.ifraCertRef` |
| `Allergen: Linalool %` | Decimal, 2 places | `allergens.linalool` |
| `Allergen: Limonene %` | Decimal, 2 places | `allergens.limonene` |
| ... (26 EU Annex III allergens) | ... | `allergens.*` |

### 4.2 MES Compound Batch → CARA Batch Record Body

| Source (MES) | Boomi Map | CARA Field |
|---|---|---|
| `BatchID` | Direct | `batchRecord.batchId` |
| `FormulaID` | MDH Lookup | `batchRecord.formulaId` |
| `VesselID` | Direct | `batchRecord.compounding.vesselId` |
| `Step: Weigh` — Material, Target, Actual, Operator | Array map | `batchRecord.compounding.steps[]` |
| `Step: Mix` — RPM, Duration, Temperature | Array map | `batchRecord.compounding.steps[]` |
| `Step: Macerate` — Start, End, Duration | Array map | `batchRecord.maceration` |
| `Yield (kg)` | Decimal, 2 places | `batchRecord.yieldKg` |

---

## 5. IFRA Compliance Engine

### 5.1 How IFRA Auto-Validation Works

1. Boomi MDH stores the IFRA category and concentration limit for every raw material.
2. When a batch compounding step includes a material, Boomi's Business Rules shape checks: `(Material Amount in Formula ÷ Total Batch Weight × 100) ≤ IFRA Limit`
3. If the material exceeds the IFRA limit for its category, Boomi routes the batch to the Exception Queue with a specific violation message.
4. The QA reviewer sees the violation in CARA's workflow and can override (with justification logged to audit trail) or reject the batch.

### 5.2 IFRA Amendment Cascade

When IFRA publishes the 50th Amendment (or any future amendment):

1. Boomi MDH admin updates the IFRA limit for affected materials (e.g., "Linalool: Cat 4 limit reduced from 4.8% to 4.2%").
2. Boomi Process triggers a batch re-validation: every formula containing that material is checked against the new limit.
3. Results populate a CARA dashboard: "23 formulas impacted. 5 exceed new limit. 18 compliant."
4. QA manager reviews impacted formulas, updates as needed, and re-releases.

Without this integration, IFRA amendment compliance is a manual spreadsheet exercise that takes weeks and misses formulas. With it, the impact assessment runs in minutes.

---

## 6. Deployment Model

### Phase 1: Pilot (Weeks 1–6)

- **Scope**: One fragrance line, one brand customer, one Boomi Atom (Dev).
- **Integration**: Supplier CoA ingestion + LIMS QC + MES batch compounding.
- **CARA**: Contentless Objects for raw materials and batches. No document migration yet.
- **Deliverable**: Working batch record pipeline from raw material receipt to CARA batch record. QA can search batches by ID and material.

### Phase 2: Production (Weeks 7–12)

- **Add**: SAP Material Master sync, e-signature workflow, audit trail.
- **Add**: Boomi Test and Prod Atoms. CARA workflow configured.
- **Add**: Customer audit evidence package export.
- **Deliverable**: Complete audit-ready batch documentation. First customer audit run using the system.

### Phase 3: Scale (Months 4–6)

- **Add**: Legacy batch record migration (paper → CARA via scan + OCR).
- **Add**: IFRA amendment cascade automation.
- **Add**: Additional manufacturing lines and brand customers.
- **Deliverable**: Full fragrance manufacturing governance platform.

---

## 7. Pricing Scenarios

| Engagement | Scope | Duration | Price |
|---|---|---|---|
| Pilot — One Line | CoA + LIMS + MES → CARA | 6 weeks | $25K–$35K |
| Full Prod — One Site | All integrations + e-sig + audit | 12 weeks | $50K–$75K |
| IFRA Automation Add-On | IFRA MDH + cascade engine | 3 weeks | $15K–$20K |
| Ongoing Managed Services | Atom monitoring, CARA updates, IFRA refresh | Monthly | $2.5K–$4K/mo |

---

*Built by a fragrance manufacturing insider with 8 years at COTY Inc. and deep expertise in Boomi AtomSphere and CARA v5.*
