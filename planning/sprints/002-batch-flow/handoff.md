# Sprint 002 Handoff Prompt — Replit

> Copy this entire prompt into a fresh Replit AI chat. Do not use a chat that already has context from a previous sprint.

---

**STOP AND READ ONLY. DO NOT WRITE CODE YET.**

You are the builder in Replit. Sprint 001 is complete — materials, formulas, and the IFRA table exist and work. Read the following files before writing any code:

1. `AGENTS.md` — operating model, rules, and Replit-specific instructions
2. `planning/state.md` — confirms Sprint 001 is done, Sprint 002 is next
3. `planning/domain.md` — fragrance manufacturing domain knowledge (focus on batch workflow, compounding, QC, IFRA, release)
4. `docs/data-model.md` — PostgreSQL schema (focus on batches, batch_compounding_steps, batch_qc_results, ifra_checks, audit_log)
5. `docs/architecture.md` — system architecture
6. `planning/sprints/002-batch-flow/requirements.md` — what we're building: full batch workflow
7. `planning/sprints/002-batch-flow/blueprint.md` — how to build it (files, components, build order)
8. `planning/sprints/002-batch-flow/acceptance.md` — what done looks like (verifiable checklist)

## Your Task

**Sprint 002 — Batch Flow.** Build the full batch manufacturing workflow — create batches from formulas, log compounding steps, enter QC results, run IFRA validation, and implement the review workflow with approval/rejection and an immutable audit trail.

### Protocol

1. **Read** all files listed above.
2. **Report your plan.** Tell me:
   - What files you will create and what files you will modify.
   - How you'll handle the status state machine (server-side enforcement of valid transitions).
   - How the compounding step form will work (pre-populated from formula ingredients, target vs. actual, tolerance).
   - How you'll enforce the IFRA gate before approval (call `validate_ifra_batch()` RPC and block if FAIL exists).
   - Any questions, ambiguities, or missing information.
3. **STOP. Do not write code yet. Wait for my explicit approval.**
4. **After I approve:** build everything specified in the blueprint. Follow the build order:
   - Create batches list page with status filter.
   - Create batch creation (select formula → auto-generate batch number).
   - Create batch detail page with status badge, sections for steps/QC/IFRA/audit.
   - Build compounding step entry (material autocomplete from formula, target pre-filled, actual entry, tolerance auto-calc).
   - Build QC results entry (odour, density, RI, GC-MS, operator).
   - Wire up IFRA validation via Supabase RPC.
   - Build review workflow (approve/reject buttons, valid transition enforcement, rejection reason prompt).
   - Build audit trail table (query audit_log, show timestamp/user/action/detail/hash).
   - Build batch timeline component (visual status progression).
   - Verify immutability (released batches block all edits).
5. **After building:** click **Run** to verify the app starts without errors. Open the Webview and test the full workflow:
   - Create a batch from a formula → log compounding steps → enter QC → run IFRA → approve through all stages → verify released batch is immutable.
   - Reject a batch → verify status = rejected.
   - Check audit log has entries for every status change.
6. **Report** what you built against the acceptance criteria. Tell me what passes, what fails, and any issues.

### Rules (from AGENTS.md)

- Do not guess business rules. Batch workflow rules are in `planning/domain.md`.
- Use `validate_ifra_batch()` PostgreSQL function — do not reimplement IFRA logic in code.
- Status transitions are enforced server-side. The client requests a transition; the server validates and executes.
- Do not build outside this sprint's scope. No dark theme, no dashboard, no DocuSign — those are Sprint 003.
- After every batch of file writes, click Run to verify the app still starts.
