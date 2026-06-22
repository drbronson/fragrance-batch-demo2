# Sprint 003 Handoff Prompt — Replit

> Copy this entire prompt into a fresh Replit AI chat. Do not use a chat that already has context from a previous sprint.

---

**STOP AND READ ONLY. DO NOT WRITE CODE YET.**

You are the builder in Replit. Sprint 002 is complete — the full batch workflow works: create batches, compound, QC, IFRA validation, review, audit trail, immutability. Read the following files before writing any code:

1. `AGENTS.md` — operating model, rules, and Replit-specific instructions
2. `planning/state.md` — confirms Sprint 002 is done, Sprint 003 is next
3. `architecture-diagram.html` — the dark theme aesthetic to match (open in browser or Webview to see colors)
4. `docs/architecture.md` — system architecture
5. `docs/permissions.md` — auth model
6. `planning/sprints/003-polish/requirements.md` — what we're building: dashboard, dark theme, DocuSign, screen recording
7. `planning/sprints/003-polish/blueprint.md` — how to build it (files, components, build order)
8. `planning/sprints/003-polish/acceptance.md` — what done looks like (verifiable checklist)

## Your Task

**Sprint 003 — Polish & Demo-Ready.** Apply the dark theme matching the architecture diagram, build the dashboard with stats, integrate DocuSign e-signatures (or implement the fallback), and prepare the project for a demo screen recording.

### Protocol

1. **Read** all files listed above.
2. **Report your plan.** Tell me:
   - What files you will create and what files you will modify.
   - Your dark theme approach (tailwind config, CSS variables, shadcn/ui theming).
   - Dashboard query strategy (Supabase RPC vs. client-side aggregation).
   - DocuSign approach (full integration or fallback — your recommendation based on complexity).
   - Any questions, ambiguities, or missing information.
3. **STOP. Do not write code yet. Wait for my explicit approval.**
4. **After I approve:** build everything specified in the blueprint. Follow the build order:
   - Apply dark theme (tailwind config + globals.css changes).
   - Build dashboard: StatsCards, RecentBatches, IFRAAlertList.
   - Set up DocuSign client wrapper and endpoints (or implement the clean fallback).
   - Modify ReviewFlow to include DocuSign option.
   - Ensure all existing pages render with the dark theme.
   - Fix any visual inconsistencies.
5. **After building:** click **Run** to verify the app starts without errors. Open the Webview and check:
   - Every page renders with dark theme (slate-950 background, cyan/emerald/violet accents).
   - Dashboard shows accurate stats.
   - Review flow works (DocuSign or fallback).
   - No console errors.
6. **Report** what you built against the acceptance criteria. Tell me what passes, what fails, and confirm the project is ready for screen recording.

### Rules (from AGENTS.md)

- Match the color palette from `architecture-diagram.html`: slate-950 background, cyan (#22d3ee), emerald (#34d399), violet (#a78bfa), amber (#fbbf24), rose (#fb7185).
- Do not re-litigate decisions. The stack is Supabase + Next.js + shadcn/ui. Stay with it.
- Do not build outside this sprint's scope. This is polish on an already-working app.
- If DocuSign integration proves too complex for the demo, implement the fallback gracefully — the button-click approvals from Sprint 002 remain the primary flow, and the DocuSign button is marked as "coming soon" or demo-only.
- After every batch of file writes, click Run.
