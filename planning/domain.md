# Domain Knowledge — Fragrance Manufacturing

> **For AI builders: read this before touching any code.** This file defines the real-world domain the software models. Business rules here drive data validation, workflow logic, and UI design.

---

## The Business

Fragrance manufacturers produce fragrance oils (the concentrated scent compound) that are sold to brands who dilute them into finished products (EDT, EDP, candles, lotions). A mid-market manufacturer might produce fragrances for 10–50 brand customers, each with 5–50 active formulas.

**Key fact:** The manufacturer does not own the brand. They are a contract manufacturer or private-label house. Their customers (Estée Lauder, L'Oréal, indie brands, etc.) audit them regularly and require full batch documentation.

---

## Core Terminology

| Term | Definition |
|---|---|
| **Raw Material** | A single ingredient — synthetic (Linalool), natural (Jasmine Absolute), or captive (proprietary molecule). |
| **INCI Name** | International Nomenclature of Cosmetic Ingredients. The standardized name for a material (e.g., "Linalool", not "3,7-dimethyl-1,6-octadien-3-ol"). |
| **CAS Number** | Chemical Abstracts Service registry number. Unique identifier for chemical substances. |
| **CoA (Certificate of Analysis)** | A supplier document proving a raw material lot meets specifications. Includes GC-MS purity, density, refractive index, odour evaluation, and IFRA certificate. Required for every received lot. |
| **IFRA** | International Fragrance Association. Issues standards that limit the concentration of fragrance materials in finished products by category (1–11). The 49th Amendment is current as of 2024. |
| **IFRA Category** | A product type (1 = lip products, 2 = deodorants, 3 = eye products, 4 = hydroalcoholic products, etc.). Each material has a different permitted concentration per category. |
| **Formula** | The recipe for a fragrance oil. Specifies which materials, at what weights, for a given total batch size. A formula might contain 15–40 ingredients. |
| **Fragrance Oil Load** | The percentage of fragrance oil in the finished product. An EDT might be 8–12% oil in ethanol. |
| **Compounding** | The process of weighing and mixing raw materials to produce a fragrance oil batch. |
| **Maceration** | Aging period after compounding. The mixture rests for 7–30 days to allow materials to marry. Temperature-controlled. |
| **QC (Quality Control)** | Tests on the finished batch: odour evaluation (does it match the gold standard?), density, refractive index, sometimes GC-MS. |
| **Batch Record** | The complete documentation of a single manufacturing lot: which materials, which lots, actual weights, operator, vessel, compounding steps, maceration, QC results, approvals. |
| **Batch Release** | The formal approval that a batch meets all specifications and can be shipped. Requires e-signatures from QA and Production Supervisor. Once released, the batch record is immutable. |
| **Audit Evidence Package** | A single export containing: batch record, all CoAs, IFRA compliance matrix, e-signature chain, and full audit log. Generated for customer audits or regulatory inquiries. |

---

## Material Types

| Type | Examples | Characteristics |
|---|---|---|
| **Synthetic** | Linalool, Hedione, Iso E Super, Galaxolide, Ethylene Brassylate | Consistent batch-to-batch. Well-characterized. GC-MS purity measurable. |
| **Natural** | Jasmine Absolute, Patchouli Oil, Bergamot Oil, Rose Otto | Variable batch-to-batch. Purity not applicable (complex mixtures). Odour evaluation is primary QC. Limited by crop yields and seasonality. |
| **Captive** | Proprietary molecules owned by specific manufacturers (Givaudan, Firmenich, IFF, Symrise) | Restricted availability. Often not on the open market. Higher cost. |

---

## Key Suppliers (for realism in mock data)

| Supplier | Known For |
|---|---|
| **Givaudan** | Largest. Synthetics + naturals + captives. |
| **Firmenich** | Synthetics. Hedione is a Firmenich captive. |
| **IFF** (International Flavors & Fragrances) | Synthetics. Iso E Super, Galaxolide. |
| **Symrise** | Synthetics + naturals. |
| **Mane** | Naturals + synthetics. Strong in naturals. |
| **Takasago** | Synthetics. Strong in musk molecules. |

---

## IFRA Categories (abridged — Category 4 is primary for MVP)

| Category | Product Type | Example Limit for Linalool |
|---|---|---|
| 1 | Lip products | 0.50% |
| 2 | Deodorants/antiperspirants | 0.33% |
| 3 | Eye products | 0.23% |
| **4** | **Hydroalcoholic products (EDT, EDP, aftershave)** | **4.80%** |
| 5 | Skin products (leave-on) | 1.80% |
| 6 | Oral products | 0.11% |
| 7 | Intimate products | 0.10% |
| 8 | Hair products (rinse-off) | 0.60% |
| 9 | Hair products (leave-on) | 1.00% |
| 10 | Household products | 100% |
| 11 | Non-skin contact | 100% |

---

## The Batch Workflow (Real-World)

1. **Formula Selection:** Production planner selects a formula for manufacturing.
2. **Material Reservation:** SAP/ERP reserves raw material lots from inventory.
3. **Compounding:** Operator weighs each material per the formula. Logs actual weight vs. target. Mixes. Records vessel, temperature, RPM, duration.
4. **Maceration:** Batch rests in temperature-controlled storage for 7–30 days.
5. **QC Testing:** Odour evaluation (gold standard comparison), density, refractive index, optionally GC-MS.
6. **IFRA Check:** Every material in the formula is validated against its IFRA Category limit. Failures block release.
7. **QA Review:** QA reviewer checks the complete batch record, CoAs, QC results, IFRA compliance.
8. **Production Supervisor Approval:** e-signature.
9. **Release:** Final e-signature. Batch record is frozen. Finished goods are released for filling and shipment.
10. **Audit:** Brand customer requests evidence package. Manufacturer exports the complete batch record in minutes (not weeks).

---

## Pain Points (What the Software Solves)

- Paper batch cards are lost, illegible, or incomplete.
- CoAs are stored as PDFs in a shared drive with no link to batch records.
- IFRA compliance is checked manually via spreadsheet — errors are common.
- When a customer audits, assembling the evidence package takes 2 weeks of full-time work.
- When IFRA issues an amendment, nobody knows which formulas are impacted.
- Batch records can theoretically be altered after release (no immutability).
- Recall scenarios require tracing a raw material lot through all batches — currently a manual search.
