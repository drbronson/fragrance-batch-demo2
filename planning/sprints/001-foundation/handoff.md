# Sprint 001 Handoff Prompt — Replit

> Copy this entire prompt into a fresh Replit AI chat. Do not use a chat that already has context from a previous sprint.

---

**STOP AND READ ONLY. DO NOT WRITE CODE YET.**

You are the builder in Replit. Read the following files in the workspace before writing any code:

1. `AGENTS.md` — operating model, rules, and Replit-specific instructions
2. `planning/domain.md` — fragrance manufacturing domain knowledge (materials, IFRA, batch workflow, terminology)
3. `docs/architecture.md` — system architecture and data flow
4. `docs/data-model.md` — PostgreSQL schema (focus on materials, formulas, formula_ingredients tables)
5. `docs/permissions.md` — auth model and access rules
6. `planning/sprints/001-foundation/requirements.md` — what we're building: materials CRUD, formula builder, IFRA table
7. `planning/sprints/001-foundation/blueprint.md` — how to build it (files, components, build order)
8. `planning/sprints/001-foundation/acceptance.md` — what done looks like (verifiable checklist)
9. `mock-data.json` — seed data with 8 real fragrance materials

## Your Task

**Sprint 001 — Foundation.** Build the materials CRUD, formula builder, and IFRA compliance table.

### Protocol

1. **Read** all files listed above.
2. **Report your plan.** Tell me:
   - What files you will create and what files you will modify.
   - Your approach to building the materials form (fields, validation), the formula builder (multi-step vs. single page), and the IFRA table (how you'll call the validation function).
   - Any questions, ambiguities, or missing information you need from me.
   - Whether you need the Supabase schema deployed before you start.
3. **STOP. Do not write code yet. Wait for my explicit approval.**
4. **After I approve:** build everything specified in the blueprint. Follow the build order:
   - Set up Next.js + shadcn/ui + Supabase client.
   - Build auth (login page, middleware).
   - Build materials list, detail, create, edit pages.
   - Build MaterialSearch and MaterialForm components.
   - Build formulas list, detail, and FormulaBuilder page.
   - Build IngredientRow and IFRAComplianceTable components.
   - Seed the database from `mock-data.json`.
5. **After building:** click **Run** to verify the app starts without errors. Open the Webview and navigate to `/login`, `/materials`, `/formulas`.
6. **Report** what you built against the acceptance criteria. Tell me:
   - Which acceptance criteria pass.
   - Which (if any) fail and why.
   - Any issues, edge cases, or things I should know.

### Rules (from AGENTS.md)

- Do not guess business rules. If something is not in `planning/domain.md`, ask.
- Do not re-litigate decisions in `planning/decisions.md`.
- Do not build outside this sprint's scope. No batch creation, no compounding steps, no dashboard — those are Sprint 002 and 003.
- After every batch of file writes, click Run to verify the app still starts.
- Use the Webview to verify the UI renders.
