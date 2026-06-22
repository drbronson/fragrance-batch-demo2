# Validation — How We Prove the System Is Correct

## What the Demo Must Prove

1. **Create a material with IFRA data** → appears in materials list with search
2. **Build a formula with 8 ingredients** → auto-calculated percentages match manual math
3. **Create a batch from a formula** → batch inherits formula ingredients as compounding steps
4. **Log compounding steps** → weigh entries saved with actual vs. target and tolerance
5. **Enter QC results** → odour, density, RI stored with operator attribution
6. **Run IFRA validation** → `validate_ifra_batch()` returns PASS/FAIL/WARNING per material
7. **IFRA violation blocks release** → batch with FAIL cannot advance to 'released'
8. **Released batch is immutable** → any attempt to modify a released batch raises an error
9. **Audit log captures all status changes** → every transition is logged with user, timestamp, and SHA-256 hash
10. **Search materials by INCI name, CAS number** → sub-second return

## Acceptance Criteria by Sprint

See each sprint's `acceptance.md` for specific pass/fail conditions.

## Manual Validation During Demo

- Open the database in Supabase Dashboard → verify `audit_log` has rows matching every status change
- Attempt to UPDATE a released batch via SQL → verify trigger blocks it
- Change a material's IFRA limit → re-run `validate_ifra_batch()` → verify a previously-PASS material now shows WARNING or FAIL

## Post-MVP

- Automated test suite (Vitest + Playwright)
- CI/CD pipeline (GitHub Actions)
- Database migration testing
