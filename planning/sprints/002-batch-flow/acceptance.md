# Sprint 002 Acceptance Criteria

## Done = All of These Pass

### 1. Batch Creation
- [ ] Navigate to `/batches` → see empty list (or batches from previous run).
- [ ] Click "New Batch" → select a formula → batch created with status "draft".
- [ ] Batch number auto-generated (e.g., "BATCH-2025-0001").
- [ ] Batch detail page shows formula name, batch number, status badge.

### 2. Compounding Steps
- [ ] Click "Start Compounding" → batch status changes to "in_progress".
- [ ] Add weigh step: select material (pre-populated from formula ingredients), target kg pre-filled, enter actual kg.
- [ ] Tolerance auto-calculated and shown (e.g., "Target: 12.00 kg, Actual: 12.02 kg, Tolerance: +0.17%").
- [ ] Add mix step: RPM 60, duration 45 min, temperature 22.0°C, operator "C. Rojas".
- [ ] All steps visible in order on batch detail page.
- [ ] After all steps entered, batch can advance to "compounded".

### 3. QC Results
- [ ] Navigate to `/batches/[id]/qc` → QC form.
- [ ] Enter: odour = PASS, notes = "Matches gold standard", density = 0.951, RI = 1.4782, GC-MS = NOT_TESTED, operator = "L. Park".
- [ ] Submit → batch advances to "qc_review".
- [ ] QC results card visible on batch detail page.

### 4. IFRA Validation
- [ ] After QC, the IFRA compliance table auto-runs.
- [ ] All materials show PASS (unless formula was edited to exceed limits).
- [ ] If a FAIL exists, the review flow shows a red warning and blocks approval.

### 5. Review Workflow
- [ ] Batch at "qc_review" → click "Approve" → batch advances to "qa_review".
- [ ] Batch at "qa_review" → click "Approve" → batch advances to "supervisor_review".
- [ ] Batch at "supervisor_review" → click "Approve" → batch advances to "released".
- [ ] Attempt to click "Approve" on a released batch → button disabled or hidden.

### 6. Rejection
- [ ] Batch at any reviewable state → click "Reject" → prompted for reason.
- [ ] Enter reason → batch status = "rejected".
- [ ] Rejected batches show red badge.

### 7. Audit Trail
- [ ] On batch detail page, see audit trail table.
- [ ] Every status change appears: who, when, old status → new status.
- [ ] SHA-256 hash shown (truncated).

### 8. Immutability
- [ ] Released batch: edit buttons are hidden or disabled.
- [ ] Attempt direct API call to modify a released batch → 403 error.
- [ ] Attempt SQL UPDATE via Supabase dashboard on a released batch → trigger blocks with error.

### 9. Technical
- [ ] `npx next build` succeeds.
- [ ] No TypeScript errors.
- [ ] Server actions enforce valid status transitions.
- [ ] `validate_ifra_batch()` is called before any transition to "qa_review" or beyond.
