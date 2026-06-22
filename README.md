# Fragrance Batch Record MVP

A web app that replaces paper batch cards and Excel for mid-market fragrance manufacturers. Raw materials → formulas → batch compounding → QC → IFRA compliance → e-signature → audit-ready release.

**Built by a fragrance manufacturing insider with 8 years at COTY Inc.**

## Quick Start (Human)

1. Read `planning/state.md` to see where we are.
2. Read `planning/domain.md` to understand fragrance manufacturing workflows.
3. Read `planning/decisions.md` to understand what's been decided.
4. Builder tools: start with `AGENTS.md`.

## Replit Quick Start

1. Push this repo to GitHub.
2. Go to Replit.com → Create Repl → Import from GitHub → paste repo URL.
3. Replit clones the scaffold. Click **Run** to install dependencies and start.
4. Set environment variables in the **Secrets** tab (lock icon).
5. Open a fresh Replit AI chat. Paste the contents of `planning/sprints/001-foundation/handoff.md`.
6. The AI reads the files, reports its plan, waits for your approval, then builds.

## Folder Map

| Folder | Purpose |
|---|---|
| `AGENTS.md` | Router for the Replit AI agent |
| `README.md` | This file — human overview |
| `.replit` | Replit configuration (run command, env vars, language) |
| `docs/` | Durable technical documentation (architecture, data model, permissions, validation) |
| `planning/` | Project state, decisions, risks, domain knowledge, sprint packs |
| `planning/sprints/` | One folder per sprint (requirements, blueprint, acceptance, handoff) |
| `src/` | Application source code (builder output — empty, ready for Sprint 001) |
| `architecture-diagram.html` | Visual system architecture (open in browser) |
| `technical-blueprint.md` | Full technical specification (source material) |
| `mock-data.json` | 8 real fragrance materials with IFRA data for seeding |
| `mvp-stack.md` | Path A build plan (Supabase + Next.js) |

## Stack

Supabase (PostgreSQL + Auth + Storage) → Next.js 14 (App Router + shadcn/ui) → DocuSign API → Replit.
