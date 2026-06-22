# Fragrance Batch MVP — Supabase + Next.js

**Build target: working demo in 2–3 weeks, solo developer. Cost: $0/month.**

---

## Stack Decision

| Layer | Choice | Why |
|---|---|---|
| Database | Supabase (PostgreSQL) | Free tier: 500MB DB, 50K rows/mo, auth, real-time |
| Auth | Supabase Auth | Email/password + magic link. Built-in RLS integration |
| Backend | Next.js API Routes + Server Actions | Same repo, no separate backend deploy |
| Frontend | Next.js 14 (App Router) + shadcn/ui | Server components, clean routing, accessible UI |
| Storage | Supabase Storage | CoA PDFs, batch records. 1GB free tier |
| e-Sign | DocuSign API | Pay-per-envelope. 0 cost until you send one |
| Hosting | Vercel (free tier) | Auto-deploy from Git. Custom domain |
| IFRA Engine | In-app logic (PostgreSQL functions) | No external dependency for IFRA validation |
| Workflow | Database state machine | `batch.status` column. No Temporal yet |

---

## 1. Database Schema

### 1.1 Core Tables

```sql
-- ============================================================
-- SUPPLIERS
-- ============================================================
CREATE TABLE suppliers (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name          TEXT NOT NULL,                          -- "Givaudan"
  contact_email TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- RAW MATERIALS (the Golden Record)
-- ============================================================
CREATE TABLE materials (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  inci_name       TEXT NOT NULL,                        -- "Linalool"
  cas_number      TEXT,                                 -- "78-70-6"
  type            TEXT NOT NULL CHECK (type IN ('synthetic', 'natural', 'captive')),
  supplier_id     UUID REFERENCES suppliers(id),
  status          TEXT NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active', 'quarantined', 'obsolete')),

  -- IFRA compliance
  ifra_category        INT NOT NULL,                    -- 1–11
  ifra_category_desc   TEXT,                            -- "Hydroalcoholic products for shaved skin"
  ifra_limit_percent   NUMERIC(5,2) NOT NULL,           -- 4.80
  is_allergen          BOOLEAN NOT NULL DEFAULT false,
  allergen_annex_ref   TEXT,                            -- "EU 1223/2009 Annex III — Entry 84"

  -- COA acceptance specs
  gcms_purity_min             NUMERIC(5,2),
  density_range_min           NUMERIC(7,4),
  density_range_max           NUMERIC(7,4),
  refractive_index_range_min  NUMERIC(7,4),
  refractive_index_range_max  NUMERIC(7,4),

  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- FORMULAS
-- ============================================================
CREATE TABLE formulas (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name                  TEXT NOT NULL,                  -- "Coastal Cedar EDT — Men's"
  description           TEXT,
  carrier               TEXT NOT NULL DEFAULT 'Ethanol 96% (denatured)',
  total_batch_weight_kg NUMERIC(10,2) NOT NULL,         -- 500.00
  fragrance_oil_load_pct NUMERIC(5,2),                  -- 12.00
  status                TEXT NOT NULL DEFAULT 'draft'
                          CHECK (status IN ('draft', 'active', 'archived')),
  created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- FORMULA INGREDIENTS (join table)
-- ============================================================
CREATE TABLE formula_ingredients (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  formula_id      UUID NOT NULL REFERENCES formulas(id) ON DELETE CASCADE,
  material_id     UUID NOT NULL REFERENCES materials(id),
  amount_kg       NUMERIC(10,4) NOT NULL,
  percent_of_total NUMERIC(6,2) GENERATED ALWAYS AS (
    (amount_kg * 100.0) / (
      SELECT f.total_batch_weight_kg FROM formulas f WHERE f.id = formula_id
    )
  ) STORED,                                          -- Auto-calculated
  percent_of_oil  NUMERIC(6,2) GENERATED ALWAYS AS (
    (amount_kg * 100.0) / (
      SELECT f.total_batch_weight_kg * f.fragrance_oil_load_pct / 100.0
      FROM formulas f WHERE f.id = formula_id
    )
  ) STORED,                                          -- Auto-calculated

  UNIQUE(formula_id, material_id)
);

-- ============================================================
-- BATCHES
-- ============================================================
CREATE TABLE batches (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_number  TEXT NOT NULL UNIQUE,                  -- "BATCH-2025-0423"
  formula_id    UUID NOT NULL REFERENCES formulas(id),
  vessel_id     TEXT,                                  -- "V-304"
  vessel_capacity_kg NUMERIC(10,2),

  -- Status state machine
  status        TEXT NOT NULL DEFAULT 'draft'
                  CHECK (status IN (
                    'draft',           -- Batch created, not yet compounded
                    'in_progress',     -- Compounding in progress
                    'compounded',      -- Compounding complete
                    'macerating',      -- In maceration
                    'qc_review',       -- QC completed, awaiting review
                    'qa_review',       -- Awaiting QA e-signature
                    'supervisor_review', -- Awaiting Supervisor e-signature
                    'released',        -- Fully approved, IMMUTABLE
                    'rejected'         -- Rejected at any stage
                  )),

  -- Compounding
  compound_date   DATE,
  compound_operator TEXT,                             -- "C. Rojas"
  compound_yield_kg NUMERIC(10,4),

  -- Maceration
  maceration_start DATE,
  maceration_end   DATE,
  maceration_duration_days INT GENERATED ALWAYS AS (
    maceration_end - maceration_start
  ) STORED,

  -- Filling
  fill_line           TEXT,
  fill_volume_ml      INT,
  bottles_produced    INT,
  first_lot_code      TEXT,
  last_lot_code       TEXT,

  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- BATCH COMPOUNDING STEPS
-- ============================================================
CREATE TABLE batch_compounding_steps (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_id      UUID NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
  step_number   INT NOT NULL,
  action        TEXT NOT NULL CHECK (action IN ('WEIGH', 'MIX', 'HEAT', 'COOL', 'MACERATE')),
  material_id   UUID REFERENCES materials(id),         -- NULL for non-weigh steps
  target_kg     NUMERIC(10,4),
  actual_kg     NUMERIC(10,4),
  tolerance_pct NUMERIC(5,2),
  temperature_c NUMERIC(5,1),
  rpm           INT,
  duration_min  INT,
  notes         TEXT,
  operator_name TEXT NOT NULL,
  completed_at  TIMESTAMPTZ NOT NULL,

  UNIQUE(batch_id, step_number)
);

-- ============================================================
-- BATCH QC RESULTS
-- ============================================================
CREATE TABLE batch_qc_results (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_id          UUID NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
  odour_evaluation  TEXT CHECK (odour_evaluation IN ('PASS', 'FAIL', 'CONDITIONAL')),
  odour_notes       TEXT,
  density           NUMERIC(7,4),
  refractive_index  NUMERIC(7,4),
  gcms_match        TEXT CHECK (gcms_match IN ('PASS', 'FAIL', 'NOT_TESTED')),
  qc_operator       TEXT NOT NULL,
  completed_at      TIMESTAMPTZ NOT NULL,

  UNIQUE(batch_id)  -- One QC result per batch
);

-- ============================================================
-- IFRA COMPLIANCE CHECKS (per batch, per material)
-- ============================================================
CREATE TABLE ifra_checks (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_id        UUID NOT NULL REFERENCES batches(id) ON DELETE CASCADE,
  material_id     UUID NOT NULL REFERENCES materials(id),
  ifra_category   INT NOT NULL,
  ifra_limit_pct  NUMERIC(5,2) NOT NULL,
  actual_pct      NUMERIC(6,2) NOT NULL,
  result          TEXT NOT NULL CHECK (result IN ('PASS', 'FAIL', 'WARNING')),
  checked_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- AUDIT LOG (append-only, immutable via RLS)
-- ============================================================
CREATE TABLE audit_log (
  id            BIGSERIAL PRIMARY KEY,
  entity_type   TEXT NOT NULL,                         -- 'batch', 'formula', 'material'
  entity_id     UUID NOT NULL,
  action        TEXT NOT NULL,                         -- 'CREATED', 'STATUS_CHANGED', 'QC_COMPLETED', etc.
  old_value     JSONB,                                 -- Previous state
  new_value     JSONB,                                 -- New state
  user_id       UUID NOT NULL REFERENCES auth.users(id),
  user_name     TEXT NOT NULL,
  metadata      JSONB,                                 -- Extra context
  sha256_hash   TEXT,                                  -- Non-repudiation hash
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Prevent any modifications to audit_log
CREATE OR REPLACE FUNCTION prevent_audit_modification()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'UPDATE' OR TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Audit log is immutable. No updates or deletes allowed.';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER audit_log_immutable
  BEFORE UPDATE OR DELETE ON audit_log
  FOR EACH ROW EXECUTE FUNCTION prevent_audit_modification();

-- ============================================================
-- INDEXES
-- ============================================================
CREATE INDEX idx_batches_status ON batches(status);
CREATE INDEX idx_batches_formula ON batches(formula_id);
CREATE INDEX idx_batches_batch_number ON batches(batch_number);
CREATE INDEX idx_audit_log_entity ON audit_log(entity_type, entity_id);
CREATE INDEX idx_audit_log_created ON audit_log(created_at DESC);
CREATE INDEX idx_ifra_checks_batch ON ifra_checks(batch_id);
CREATE INDEX idx_materials_inci ON materials(inci_name);
CREATE INDEX idx_materials_cas ON materials(cas_number);
CREATE INDEX idx_materials_ifra ON materials(ifra_category, ifra_limit_percent);
```

---

## 2. Row-Level Security (RLS)

```sql
-- ============================================================
-- RLS: Supabase Auth integration
-- ============================================================

-- Enable RLS on all tables
ALTER TABLE materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE formulas ENABLE ROW LEVEL SECURITY;
ALTER TABLE formula_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE batch_compounding_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE batch_qc_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE ifra_checks ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log ENABLE ROW LEVEL SECURITY;

-- Simple MVP policy: authenticated users can read/write everything
-- For production: scope by organization_id
CREATE POLICY "Authenticated users can read materials"
  ON materials FOR SELECT TO authenticated USING (true);

CREATE POLICY "Authenticated users can insert materials"
  ON materials FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Authenticated users can update materials"
  ON materials FOR UPDATE TO authenticated USING (true);

-- (repeat for all tables — or write a helper function)

-- Audit log: read-only for authenticated. Inserts from trigger only.
CREATE POLICY "Audit log is readable"
  ON audit_log FOR SELECT TO authenticated USING (true);

-- No direct inserts to audit_log — only via triggers
CREATE POLICY "Audit log inserts via trigger only"
  ON audit_log FOR INSERT TO authenticated
  WITH CHECK (false);  -- Block direct inserts; triggers bypass RLS
```

---

## 3. PostgreSQL Functions

### 3.1 IFRA Validation

```sql
-- Validate IFRA compliance for a specific batch against its formula
CREATE OR REPLACE FUNCTION validate_ifra_batch(p_batch_id UUID)
RETURNS TABLE(
  material_name TEXT,
  ifra_category INT,
  ifra_limit NUMERIC(5,2),
  actual_percent NUMERIC(6,2),
  result TEXT
) AS $$
BEGIN
  -- Clear previous checks for this batch
  DELETE FROM ifra_checks WHERE batch_id = p_batch_id;

  -- Insert new checks
  INSERT INTO ifra_checks (batch_id, material_id, ifra_category, ifra_limit_pct, actual_pct, result)
  SELECT
    p_batch_id,
    fi.material_id,
    m.ifra_category,
    m.ifra_limit_percent,
    fi.percent_of_total,
    CASE
      WHEN fi.percent_of_total > m.ifra_limit_percent THEN 'FAIL'
      WHEN fi.percent_of_total > m.ifra_limit_percent * 0.9 THEN 'WARNING'
      ELSE 'PASS'
    END
  FROM formula_ingredients fi
  JOIN materials m ON m.id = fi.material_id
  JOIN batches b ON b.id = p_batch_id
  WHERE fi.formula_id = b.formula_id;

  -- Return results
  RETURN QUERY
  SELECT
    m.inci_name,
    ic.ifra_category,
    ic.ifra_limit_pct,
    ic.actual_pct,
    ic.result
  FROM ifra_checks ic
  JOIN materials m ON m.id = ic.material_id
  WHERE ic.batch_id = p_batch_id;
END;
$$ LANGUAGE plpgsql;
```

### 3.2 Audit Log Trigger

```sql
-- Auto-log batch status changes to audit_log
CREATE OR REPLACE FUNCTION log_batch_status_change()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO audit_log (entity_type, entity_id, action, old_value, new_value, user_id, user_name, sha256_hash)
    VALUES (
      'batch',
      NEW.id,
      'STATUS_CHANGED',
      jsonb_build_object('status', OLD.status),
      jsonb_build_object('status', NEW.status),
      auth.uid(),
      (SELECT raw_user_meta_data->>'full_name' FROM auth.users WHERE id = auth.uid()),
      encode(sha256((NEW.id || NEW.status || now())::bytea), 'hex')
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER batch_status_audit
  AFTER UPDATE ON batches
  FOR EACH ROW EXECUTE FUNCTION log_batch_status_change();
```

### 3.3 e-Signature: Prevent Post-Release Edits

```sql
CREATE OR REPLACE FUNCTION prevent_released_batch_edit()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status = 'released' THEN
    RAISE EXCEPTION 'Batch % is RELEASED and immutable. No modifications allowed.', OLD.batch_number;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER batch_released_immutable
  BEFORE UPDATE ON batches
  FOR EACH ROW EXECUTE FUNCTION prevent_released_batch_edit();
```

---

## 4. Next.js App Structure

```
fragrance-mvp/
├── app/
│   ├── layout.tsx                    # Root layout: Supabase provider, nav
│   ├── page.tsx                      # Dashboard: recent batches, IFRA alerts
│   │
│   ├── (auth)/
│   │   ├── login/page.tsx            # Email/password login
│   │   └── callback/route.ts         # Auth callback handler
│   │
│   ├── dashboard/
│   │   ├── page.tsx                  # Overview: batch counts, IFRA status, alerts
│   │   ├── layout.tsx                # Sidebar nav
│   │   └── loading.tsx               # Skeleton
│   │
│   ├── materials/
│   │   ├── page.tsx                  # Material list with search
│   │   ├── [id]/page.tsx             # Single material detail + IFRA info
│   │   ├── new/page.tsx              # Add new material
│   │   └── edit/[id]/page.tsx        # Edit material
│   │
│   ├── formulas/
│   │   ├── page.tsx                  # Formula list
│   │   ├── [id]/page.tsx             # Formula detail with IFRA compliance matrix
│   │   ├── new/page.tsx              # New formula builder (multi-step form)
│   │   └── edit/[id]/page.tsx        # Edit formula
│   │
│   ├── batches/
│   │   ├── page.tsx                  # Batch list with status filter
│   │   ├── [id]/
│   │   │   ├── page.tsx              # Batch detail: steps, QC, IFRA, audit
│   │   │   ├── compound/page.tsx     # Compounding step entry (weigh/mix)
│   │   │   ├── qc/page.tsx           # QC results entry
│   │   │   ├── review/page.tsx       # QA/Supervisor review + e-sign flow
│   │   │   └── export/route.ts       # Audit PDF export endpoint
│   │   └── new/page.tsx              # Create batch from formula
│   │
│   ├── audit/
│   │   └── page.tsx                  # Audit log viewer with filters
│   │
│   └── settings/
│       └── page.tsx                  # Profile, organization settings
│
├── components/
│   ├── ui/                           # shadcn/ui components
│   ├── batch/
│   │   ├── BatchStatusBadge.tsx      # Color-coded status pill
│   │   ├── BatchTimeline.tsx         # Visual status progression
│   │   ├── CompoundingStepForm.tsx   # Weigh/mix step entry
│   │   ├── IFRAComplianceTable.tsx   # Per-material IFRA results
│   │   ├── QCResultsCard.tsx         # QC data display
│   │   ├── AuditTrailTable.tsx       # Scrollable audit log
│   │   └── ReviewFlow.tsx            # e-sign workflow UI
│   ├── materials/
│   │   ├── MaterialSearch.tsx        # Debounced material search
│   │   └── MaterialForm.tsx          # Add/edit material form
│   ├── formulas/
│   │   ├── FormulaBuilder.tsx        # Multi-step formula creation
│   │   ├── IngredientRow.tsx         # Single ingredient with autocomplete
│   │   └── IFRAWarningBanner.tsx     # "4.2% exceeds Cat 4 limit!" banner
│   ├── dashboard/
│   │   ├── StatsCards.tsx            # Batch counts, IFRA violations, etc.
│   │   ├── RecentBatches.tsx         # Last 10 batches
│   │   └── IFRAAlertList.tsx         # Batches with IFRA warnings/failures
│   └── layout/
│       ├── Sidebar.tsx               # App navigation
│       └── TopBar.tsx                # User menu, search
│
├── lib/
│   ├── supabase/
│   │   ├── client.ts                 # Browser client
│   │   ├── server.ts                 # Server client (cookies)
│   │   └── middleware.ts             # Auth middleware
│   ├── db/
│   │   ├── materials.ts              # Material queries
│   │   ├── formulas.ts               # Formula queries
│   │   ├── batches.ts                # Batch queries + status transitions
│   │   └── audit.ts                  # Audit log queries
│   ├── ifra/
│   │   ├── validate.ts               # IFRA validation logic
│   │   └── types.ts                  # IFRA category constants
│   ├── docusign/
│   │   └── client.ts                 # DocuSign API wrapper
│   ├── pdf/
│   │   └── generate-audit-package.ts # Gotenberg or PDFKit for audit export
│   └── utils.ts                      # Formatters, helpers
│
├── types/
│   └── database.ts                   # Generated Supabase types
│
├── supabase/
│   ├── migrations/                   # SQL migration files
│   └── seed.sql                      # Mock data from our JSON
│
├── .env.local                        # Supabase URL, anon key
├── package.json
├── next.config.js
└── tailwind.config.ts
```

---

## 5. Key Component: IFRA Compliance Table

This is the demo's money shot. The component that makes a QA manager say "I need this."

```tsx
// components/batch/IFRAComplianceTable.tsx
"use client";

import { useEffect, useState } from "react";
import { createClient } from "@/lib/supabase/client";

type IFRACheck = {
  material_name: string;
  ifra_category: number;
  ifra_limit: number;
  actual_percent: number;
  result: "PASS" | "FAIL" | "WARNING";
};

export function IFRAComplianceTable({ batchId }: { batchId: string }) {
  const [checks, setChecks] = useState<IFRACheck[]>([]);
  const supabase = createClient();

  useEffect(() => {
    // Call the IFRA validation function
    supabase.rpc("validate_ifra_batch", { p_batch_id: batchId })
      .then(({ data }) => setChecks(data || []));
  }, [batchId]);

  const anyFailures = checks.some(c => c.result === "FAIL");

  return (
    <div>
      {anyFailures && (
        <div className="bg-red-950 border border-red-800 text-red-200 p-4 rounded-lg mb-4">
          ⚠️ IFRA VIOLATION — This batch exceeds IFRA limits. Cannot proceed to release.
        </div>
      )}

      <table className="w-full">
        <thead>
          <tr className="text-left text-slate-400 text-sm">
            <th>Material</th>
            <th>IFRA Cat</th>
            <th>Limit %</th>
            <th>Actual %</th>
            <th>Result</th>
          </tr>
        </thead>
        <tbody>
          {checks.map((check) => (
            <tr key={check.material_name} className="border-t border-slate-800">
              <td className="py-2 font-medium">{check.material_name}</td>
              <td>Cat {check.ifra_category}</td>
              <td>{check.ifra_limit}%</td>
              <td>{check.actual_percent}%</td>
              <td>
                <span className={
                  check.result === "PASS" ? "text-emerald-400" :
                  check.result === "WARNING" ? "text-amber-400" :
                  "text-red-400 font-bold"
                }>
                  {check.result}
                </span>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
```

---

## 6. Build Order (This Weekend)

### Saturday Morning: Foundation
```bash
npx create-next-app@latest fragrance-mvp --typescript --tailwind --app
cd fragrance-mvp
npx shadcn@latest init
npx shadcn@latest add button card table badge tabs form input select dialog

npm install @supabase/supabase-js @supabase/ssr
```

1. Create Supabase project (free tier).
2. Run the full SQL schema in Supabase SQL Editor.
3. Run `npx supabase login && npx supabase link --project-ref <id>`.
4. Generate types: `npx supabase gen types typescript --linked > types/database.ts`.
5. Set up Supabase auth middleware in `lib/supabase/`.

### Saturday Afternoon: Core Data
6. Build the **Materials page** — list + search + create/edit form.
7. Seed the database with 8 materials from our `mock-data.json`.
8. Build the **Formulas page** — list + detail view + formula builder (add ingredients with material autocomplete).
9. Create the "Coastal Cedar EDT" formula using the UI.

### Sunday: The Batch Flow (the real demo)
10. Build **Batch creation** — select formula → create batch → auto-populate compounding steps from formula ingredients.
11. Build the **Compounding Step Entry** — weigh each material, log actual vs. target, mix step, operator capture.
12. Build the **QC Results Entry** — odour, density, refractive index.
13. Build the **IFRA Compliance Table** — run validation, show PASS/FAIL/WARNING per material.
14. Build the **Batch Detail page** — timeline of status, IFRA table, QC card, audit log.
15. Build the **Review Flow** — simple status progression buttons ("Approve → QA Review", "Approve → Release").

### Next Week: Polish + Demo-Ready
16. Dashboard page with stats.
17. Dark theme with slate-950 background (matches your architecture diagram aesthetic).
18. Add DocuSign placeholder button (or skip for demo — status transition is enough to show the flow).
19. Record a 90-second walkthrough: create formula → create batch → compound → run QC → run IFRA → review → release → search in audit log.

---

## 7. What This Demo Proves to a Client

- **Industry authenticity**: Real INCI names, CAS numbers, IFRA categories. They'll see Hedione at 1.80% with a Cat 4 limit of 35.0% and know you've done this before.
- **IFRA automation**: "You mean I don't have to manually check every formula against the IFRA spreadsheet anymore?"
- **Audit readiness**: "Show me every batch that used Givaudan-sourced Linalool in the last 6 months." One query. Two seconds.
- **Immutable records**: Once released, the batch is frozen. No edits. No deletion. Full audit trail. This is what customer auditors ask for.
- **No enterprise licensing**: "This runs on what? $0/month?" That's the closing line.
