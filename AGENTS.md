# AGENTS.md — Fragrance Batch Record MVP

> For the Replit AI agent. Read this first.

## What This Project Is

A web app that replaces paper batch cards and Excel tracking for mid-market fragrance manufacturers. Raw materials → formulas → batch compounding → QC → IFRA compliance → e-signature → audit-ready release. Built by a fragrance manufacturing insider with 8 years at COTY Inc.

## Operating Model

Architect-builder method. The `planning/` folder is the source of truth. You execute one sprint at a time from approved sprint packs in `planning/sprints/`. Do not improvise. Do not guess business rules.

## Read Order

1. `planning/state.md` — where we are right now
2. `planning/domain.md` — business domain: terminology, rules, workflows
3. `docs/architecture.md` — system architecture and data flow
4. `docs/data-model.md` — database schema (authoritative)
5. `planning/decisions.md` — decisions already made (do NOT re-litigate)
6. `planning/risks.md` — known risks and mitigations

## Sprint Workflow

1. Read the current sprint pack: `requirements.md`, `blueprint.md`, `acceptance.md`.
2. **Report your plan.** What files you'll create, what you'll modify, your approach. Ask any questions.
3. **STOP. Do not write code yet. Wait for my approval.**
4. After approval: build everything specified in the blueprint.
5. Click **Run** to verify the build succeeds. Open the Webview to confirm the UI renders.
6. Report what you built against the acceptance criteria. Tell me what passes and what doesn't.

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Next.js 14 (App Router) |
| Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth |
| UI | shadcn/ui + Tailwind |
| e-Signature | DocuSign API (pay-per-envelope) |
| Hosting | Replit |

## Replit-Specific

- **Run command:** `npm run dev`
- **Dependencies:** `package.json` (install with `npm install`)
- **Environment variables:** Stored in Replit Secrets tab (lock icon in sidebar). Required: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `DOCUSIGN_INTEGRATION_KEY`, `DOCUSIGN_USER_ID`, `DOCUSIGN_ACCOUNT_ID`, `DOCUSIGN_PRIVATE_KEY`
- **Verify:** Click Run → app starts at localhost:3000 → Webview shows the app
- **Database setup:** The PostgreSQL schema is in `mvp-stack.md` §1.1. Run this SQL in the Supabase SQL Editor before Sprint 001.

## Rules

- **Do not guess business rules.** Everything is documented in `planning/domain.md`. Fragrance manufacturing has real regulatory requirements — IFRA limits, 21 CFR Part 11, allergen declarations. If something is not in domain.md, ask.
- **Do not re-litigate decisions** in `planning/decisions.md`.
- **Do not build outside the current sprint's scope.** If you discover something that belongs in a later sprint, note it. Do not build it.
- **After every batch of file writes, click Run to verify the app still starts.** Catch errors early.
- **Use the Webview** to navigate through pages and verify the UI renders correctly.
- **Status field is authoritative.** The `batches.status` column drives the entire batch workflow. Follow the state machine in `docs/data-model.md`.
- **IFRA validation uses the PostgreSQL function `validate_ifra_batch()`.** Do not reimplement in application code.
- **Audit log is append-only.** The `audit_log` table blocks UPDATE and DELETE via trigger.
- **Released batches are immutable.** The `batches` table blocks modifications when `status = 'released'`.
- **Use `mock-data.json`** for seed data. Real fragrance materials, real CAS numbers, real IFRA limits.
