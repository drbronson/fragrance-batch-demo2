# Sprint 002 Requirements — Batch Flow

## What We're Building

The full batch manufacturing workflow. Users create batches from formulas, log compounding steps (weigh each material, mix, record actuals), enter QC results, and progress the batch through a review workflow with approval steps and an immutable audit trail.

## Why

Sprint 001 proved the materials and formulas infrastructure works. Sprint 002 adds the operational workflow — the core value prop. A batch QA manager can now trace a batch from formula selection through compounding, QC, IFRA validation, and approval — all in the system, no paper.

## User Stories

1. **As a production planner**, I can create a new batch by selecting a formula.
2. **As a compounder/operator**, I can log each compounding step: select material, enter target and actual weight, record temperature, vessel, and sign with my name.
3. **As a compounder**, I see auto-calculated tolerance between target and actual.
4. **As a QC technician**, I can enter QC results for a batch: odour evaluation (pass/fail/conditional), density, refractive index, GC-MS result, and notes.
5. **As a QA reviewer**, I can see the complete batch record: all compounding steps, QC results, and IFRA compliance matrix.
6. **As a QA reviewer**, I can approve a batch to the next status, or reject it.
7. **As anyone**, I can see the audit trail for a batch showing every status change with who, when, and what changed.
8. **As a QA manager**, I know a released batch cannot be edited — the system enforces immutability.

## Out of Scope

- DocuSign e-signature integration (Sprint 003) — approvals are button clicks for now
- Dashboard with batch stats (Sprint 003)
- Batch export as PDF evidence package (Sprint 003)
- Filling line data entry (post-MVP)
- Maceration tracking beyond start/end dates

## Dependencies

- Sprint 001 complete (materials and formulas exist)
- `validate_ifra_batch()` function deployed
- Status state machine triggers deployed
- Audit log trigger deployed
