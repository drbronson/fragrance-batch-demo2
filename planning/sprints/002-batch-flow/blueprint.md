# Sprint 002 Blueprint — Batch Flow

## Files to Create/Modify

```
src/
├── app/
│   └── batches/
│       ├── page.tsx                  # Batch list with status filter
│       ├── [id]/
│       │   ├── page.tsx              # Batch detail: steps, QC, IFRA, audit, review buttons
│       │   ├── compound/page.tsx     # Compounding step entry
│       │   ├── qc/page.tsx           # QC results entry
│       │   ├── review/page.tsx       # Review workflow (approve/reject)
│       │   └── export/route.ts       # Audit PDF export (stub for Sprint 003)
│       └── new/page.tsx              # Create batch from formula
│
├── components/
│   ├── batch/
│   │   ├── BatchStatusBadge.tsx      # Color-coded status pill
│   │   ├── BatchTimeline.tsx         # Visual status progression
│   │   ├── CompoundingStepForm.tsx   # Weigh/mix step entry form
│   │   ├── QCResultsCard.tsx         # QC data display
│   │   ├── AuditTrailTable.tsx       # Scrollable audit log
│   │   └── ReviewFlow.tsx            # Approve/reject buttons + status progression
│   └── formulas/
│       └── IFRAComplianceTable.tsx   # MODIFY: accept batchId, use validate_ifra_batch()
│
├── lib/
│   └── db/
│       ├── batches.ts                # Batch CRUD + status transitions
│       └── audit.ts                  # Audit log queries
```

## API Design

### Server Actions / API Routes

| Endpoint | Method | Purpose |
|---|---|---|
| `/api/batches` | POST | Create batch from formula |
| `/api/batches/[id]/compound` | POST | Add compounding step |
| `/api/batches/[id]/qc` | POST | Submit QC results |
| `/api/batches/[id]/review` | POST | Advance status (approve/reject) |
| `/api/batches/[id]` | GET | Full batch detail with joins |

### Status Transitions (Enforced Server-Side)

```typescript
const VALID_TRANSITIONS: Record<string, string[]> = {
  'draft':              ['in_progress'],
  'in_progress':        ['compounded', 'rejected'],
  'compounded':         ['macerating', 'rejected'],
  'macerating':         ['qc_review', 'rejected'],
  'qc_review':          ['qa_review', 'rejected'],
  'qa_review':          ['supervisor_review', 'rejected'],
  'supervisor_review':  ['released', 'rejected'],
  'released':           [],  // Terminal — immutable
  'rejected':           [],  // Terminal
};
```

Each transition:
1. Validates the transition is legal.
2. Calls `validate_ifra_batch()` if transitioning to `qa_review` or beyond.
3. Blocks if IFRA has FAIL results.
4. Updates `batches.status`.
5. Trigger auto-logs to `audit_log`.

## Component Design

### BatchStatusBadge.tsx
Renders the current status as a colored pill.
- draft = gray, in_progress = blue, compounded = cyan, macerating = purple, qc_review = yellow, qa_review = orange, supervisor_review = amber, released = emerald, rejected = red.

### BatchTimeline.tsx
Horizontal or vertical timeline showing the batch's status progression.
- Completed steps: filled dots + timestamp.
- Current step: pulsing dot.
- Future steps: empty dots.
- Rejected: red X.

### CompoundingStepForm.tsx
- Dynamic form: material select (from formula ingredients), target kg (pre-filled from formula), actual kg (operator enters), tolerance auto-calculated.
- Action type: WEIGH or MIX (select).
- For MIX: no material, just RPM, duration, temperature, notes.
- Operator name: text input.
- Submit adds to `batch_compounding_steps`.

### ReviewFlow.tsx
- Shows current status.
- If batch is in a reviewable state, shows "Approve" button (advances to next status) and "Reject" button (moves to rejected).
- Reject requires a reason (stored in audit_log metadata).
- After transition, refreshes the batch detail.

### AuditTrailTable.tsx
- Fetches `audit_log` for the batch, ordered by `created_at DESC`.
- Columns: timestamp, user, action, detail (old → new).
- SHA-256 hash shown as truncated hex (first 12 chars) for verification.

## Build Order

1. Create batches list page with status filter.
2. Create batch creation page (select formula → create batch).
3. Create batch detail page with status badge and empty sections.
4. Build compounding step entry page.
5. Build QC results entry page.
6. Wire up IFRA validation (call `validate_ifra_batch()` on batch load).
7. Build review flow with approve/reject buttons.
8. Build audit trail table.
9. Build batch timeline component.
10. Verify immutability: attempt to edit a released batch → error.
