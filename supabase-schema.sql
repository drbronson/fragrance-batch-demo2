-- ============================================================
-- FIXED: Supabase-Ready PostgreSQL Schema
-- Subqueries removed from GENERATED columns. Use views or app code instead.
-- ============================================================

-- ============================================================
-- SUPPLIERS
-- ============================================================
CREATE TABLE suppliers (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name          TEXT NOT NULL,
  contact_email TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- RAW MATERIALS (the Golden Record)
-- ============================================================
CREATE TABLE materials (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  inci_name       TEXT NOT NULL,
  cas_number      TEXT,
  type            TEXT NOT NULL CHECK (type IN ('synthetic', 'natural', 'captive')),
  supplier_id     UUID REFERENCES suppliers(id),
  status          TEXT NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active', 'quarantined', 'obsolete')),
  ifra_category        INT NOT NULL,
  ifra_category_desc   TEXT,
  ifra_limit_percent   NUMERIC(5,2) NOT NULL,
  is_allergen          BOOLEAN NOT NULL DEFAULT false,
  allergen_annex_ref   TEXT,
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
  name                  TEXT NOT NULL,
  description           TEXT,
  carrier               TEXT NOT NULL DEFAULT 'Ethanol 96% (denatured)',
  total_batch_weight_kg NUMERIC(10,2) NOT NULL,
  fragrance_oil_load_pct NUMERIC(5,2),
  status                TEXT NOT NULL DEFAULT 'draft'
                          CHECK (status IN ('draft', 'active', 'archived')),
  created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- FORMULA INGREDIENTS (join table — no subquery generated columns)
-- Percentages calculated in app code or via the view below
-- ============================================================
CREATE TABLE formula_ingredients (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  formula_id      UUID NOT NULL REFERENCES formulas(id) ON DELETE CASCADE,
  material_id     UUID NOT NULL REFERENCES materials(id),
  amount_kg       NUMERIC(10,4) NOT NULL,
  UNIQUE(formula_id, material_id)
);

-- ============================================================
-- VIEW: Formula ingredients with calculated percentages
-- Use this instead of the raw table when displaying formula details
-- ============================================================
CREATE VIEW formula_ingredients_view AS
SELECT
  fi.id,
  fi.formula_id,
  fi.material_id,
  fi.amount_kg,
  (fi.amount_kg * 100.0 / NULLIF(f.total_batch_weight_kg, 0)) AS percent_of_total,
  (fi.amount_kg * 100.0 / NULLIF(f.total_batch_weight_kg * f.fragrance_oil_load_pct / 100.0, 0)) AS percent_of_oil,
  m.inci_name,
  m.cas_number,
  m.ifra_category,
  m.ifra_limit_percent,
  m.is_allergen
FROM formula_ingredients fi
JOIN formulas f ON f.id = fi.formula_id
JOIN materials m ON m.id = fi.material_id;

-- ============================================================
-- BATCHES
-- ============================================================
CREATE TABLE batches (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_number  TEXT NOT NULL UNIQUE,
  formula_id    UUID NOT NULL REFERENCES formulas(id),
  vessel_id     TEXT,
  vessel_capacity_kg NUMERIC(10,2),
  status        TEXT NOT NULL DEFAULT 'draft'
                  CHECK (status IN (
                    'draft',
                    'in_progress',
                    'compounded',
                    'macerating',
                    'qc_review',
                    'qa_review',
                    'supervisor_review',
                    'released',
                    'rejected'
                  )),
  compound_date   DATE,
  compound_operator TEXT,
  compound_yield_kg NUMERIC(10,4),
  maceration_start DATE,
  maceration_end   DATE,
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
  material_id   UUID REFERENCES materials(id),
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
  UNIQUE(batch_id)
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
-- AUDIT LOG (append-only, immutable)
-- ============================================================
CREATE TABLE audit_log (
  id            BIGSERIAL PRIMARY KEY,
  entity_type   TEXT NOT NULL,
  entity_id     UUID NOT NULL,
  action        TEXT NOT NULL,
  old_value     JSONB,
  new_value     JSONB,
  user_id       TEXT NOT NULL,
  user_name     TEXT NOT NULL,
  metadata      JSONB,
  sha256_hash   TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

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
-- ROW-LEVEL SECURITY (Simple MVP — authenticated users have full access)
-- ============================================================
ALTER TABLE materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE formulas ENABLE ROW LEVEL SECURITY;
ALTER TABLE formula_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE batch_compounding_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE batch_qc_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE ifra_checks ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log ENABLE ROW LEVEL SECURITY;

-- Authenticated users can read/write all business tables
CREATE POLICY "auth_read" ON materials FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert" ON materials FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "auth_update" ON materials FOR UPDATE TO authenticated USING (true);
CREATE POLICY "auth_read" ON formulas FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert" ON formulas FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "auth_update" ON formulas FOR UPDATE TO authenticated USING (true);
CREATE POLICY "auth_read" ON formula_ingredients FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert" ON formula_ingredients FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "auth_update" ON formula_ingredients FOR UPDATE TO authenticated USING (true);
CREATE POLICY "auth_delete" ON formula_ingredients FOR DELETE TO authenticated USING (true);
CREATE POLICY "auth_read" ON batches FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert" ON batches FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "auth_update" ON batches FOR UPDATE TO authenticated USING (true);
CREATE POLICY "auth_read" ON batch_compounding_steps FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert" ON batch_compounding_steps FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "auth_read" ON batch_qc_results FOR SELECT TO authenticated USING (true);
CREATE POLICY "auth_insert" ON batch_qc_results FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "auth_read" ON ifra_checks FOR SELECT TO authenticated USING (true);

-- Audit log: readable by authenticated users, insert-only via triggers
CREATE POLICY "auth_read" ON audit_log FOR SELECT TO authenticated USING (true);
CREATE POLICY "block_direct_insert" ON audit_log FOR INSERT TO authenticated WITH CHECK (false);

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

-- ============================================================
-- FUNCTIONS
-- ============================================================

-- Validate IFRA compliance for a batch against its formula
CREATE OR REPLACE FUNCTION validate_ifra_batch(p_batch_id UUID)
RETURNS TABLE(
  material_name TEXT,
  ifra_category INT,
  ifra_limit NUMERIC(5,2),
  actual_percent NUMERIC(6,2),
  result TEXT
) AS $$
DECLARE
  v_formula_id UUID;
  v_total_weight NUMERIC(10,2);
  v_oil_load_pct NUMERIC(5,2);
BEGIN
  -- Get formula info for the batch
  SELECT b.formula_id, f.total_batch_weight_kg, f.fragrance_oil_load_pct
  INTO v_formula_id, v_total_weight, v_oil_load_pct
  FROM batches b JOIN formulas f ON f.id = b.formula_id
  WHERE b.id = p_batch_id;

  -- Clear previous checks
  DELETE FROM ifra_checks WHERE batch_id = p_batch_id;

  -- Insert new checks
  INSERT INTO ifra_checks (batch_id, material_id, ifra_category, ifra_limit_pct, actual_pct, result)
  SELECT
    p_batch_id,
    fi.material_id,
    m.ifra_category,
    m.ifra_limit_percent,
    (fi.amount_kg * 100.0 / v_total_weight)::NUMERIC(6,2),
    CASE
      WHEN (fi.amount_kg * 100.0 / v_total_weight) > m.ifra_limit_percent THEN 'FAIL'
      WHEN (fi.amount_kg * 100.0 / v_total_weight) > m.ifra_limit_percent * 0.9 THEN 'WARNING'
      ELSE 'PASS'
    END
  FROM formula_ingredients fi
  JOIN materials m ON m.id = fi.material_id
  WHERE fi.formula_id = v_formula_id;

  -- Return results
  RETURN QUERY
  SELECT
    m.inci_name::TEXT,
    ic.ifra_category,
    ic.ifra_limit_pct,
    ic.actual_pct,
    ic.result::TEXT
  FROM ifra_checks ic
  JOIN materials m ON m.id = ic.material_id
  WHERE ic.batch_id = p_batch_id
  ORDER BY ic.result, m.inci_name;
END;
$$ LANGUAGE plpgsql;

-- Prevent modifications to released batches
CREATE OR REPLACE FUNCTION prevent_released_batch_edit()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status = 'released' THEN
    RAISE EXCEPTION 'Batch % is RELEASED and immutable.', OLD.batch_number;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER batch_released_immutable
  BEFORE UPDATE ON batches
  FOR EACH ROW EXECUTE FUNCTION prevent_released_batch_edit();
