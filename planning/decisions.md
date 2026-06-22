# Decisions Log

*Do not re-litigate these without new information. Date format: YYYY-MM-DD.*

---

## DEC-001: Target Market
**Date:** 2025-06-22
**Decision:** Target mid-market fragrance manufacturers (contract fillers, indie brand co-packers, private-label houses). NOT government agencies.
**Rationale:** Founder has 8 years at COTY Inc. Deep domain expertise in fragrance manufacturing, IFRA compliance, batch documentation. Government path had procurement and ethics obstacles. Fragrance market is smaller (~100–150 companies in the US) but every one has the same integration pain, and referral is automatic within the niche.
**Alternatives considered:** Government iPaaS (rejected — procurement cycle 14+ months, conflict of interest), general private sector (rejected — no domain moat), pharma/food/cosmetics multi-vertical launch (rejected — dilutes specialization).

---

## DEC-002: Technology Stack
**Date:** 2025-06-22
**Decision:** Supabase + Next.js 14 + shadcn/ui + DocuSign API. NOT CARA + Boomi.
**Rationale:** CARA + Boomi = $90K–$140K/year in platform licensing, incompatible with bootstrap. Supabase free tier ($0) + Vercel free tier ($0) achieves same functional spec at two orders of magnitude less cost. DocuSign pay-per-envelope replaces CARA's built-in e-signature.
**Alternatives considered:** Path B (FastAPI + PostgreSQL + MinIO + Temporal + ES — rejected for MVP, too slow to first demo), staying with CARA/Boomi (rejected — cost-prohibitive for solo bootstrap).

---

## DEC-003: Auth Provider
**Date:** 2025-06-22
**Decision:** Supabase Auth (email/password + magic link). Single-org, no multi-tenancy for MVP.
**Rationale:** Built into Supabase. Zero config. RLS integrates directly. Multi-tenancy is premature for a demo.
**Alternatives considered:** Auth0 (rejected — separate service, adds complexity), NextAuth (rejected — Supabase Auth is tighter integration).

---

## DEC-004: Workflow Engine
**Date:** 2025-06-22
**Decision:** PostgreSQL state machine (`batches.status` column). No Temporal.io for MVP.
**Rationale:** Simple status transitions (draft → in_progress → compounded → ... → released). Temporal is overkill for a single-digit number of status states. Add Temporal if workflows become complex (parallel approvals, SLA timers, escalation).
**Alternatives considered:** Temporal.io (deferred to post-MVP), Camunda (rejected — Java dependency).

---

## DEC-005: IFRA Validation Engine
**Date:** 2025-06-22
**Decision:** PostgreSQL function (`validate_ifra_batch()`), not application code.
**Rationale:** Validation runs as a set operation over material IFRA limits vs. formula percentages — naturally a database query. Keeps business logic in one place. Generates `ifra_checks` rows with PASS/FAIL/WARNING per material.
**Alternatives considered:** In-app TypeScript validation (rejected — would duplicate logic if multiple endpoints call it), external microservice (rejected — premature).

---

## DEC-006: Immutability Strategy
**Date:** 2025-06-22
**Decision:** PostgreSQL triggers + RLS. Two triggers: (1) `audit_log_immutable` prevents UPDATE/DELETE on audit_log. (2) `batch_released_immutable` prevents all modifications to batches with `status = 'released'`.
**Rationale:** Database-level enforcement is stronger than application-level. Cannot be bypassed by a bug or a direct DB connection.
**Alternatives considered:** Application-level checks (rejected — bypassable), blockchain (rejected — absurd for this use case).

---

## DEC-007: Demo Scope
**Date:** 2025-06-22
**Decision:** 3 sprints to working demo. Sprint 001: Foundation. Sprint 002: Batch Flow. Sprint 003: Polish.
**Rationale:** A QA manager who sees the IFRA compliance table rendering with real data is the conversion moment. Everything after that (DocuSign wire-up, dark theme, screen recording) is polish on a proven concept.
**Alternatives considered:** Build everything in one sprint (rejected — violates architect-builder method, leads to context bloat).

---

## DEC-008: Source of Truth
**Date:** 2025-06-22
**Decision:** This file folder system is the source of truth. Not chat history. Not memory.
**Rationale:** AI builder tools (Codex, Claude Code) read files, not chat threads. Every sprint starts with a clean context window pointed at the current sprint pack. Decisions documented here prevent re-litigation.
**Alternatives considered:** Chat-thread-as-source-of-truth (rejected — messy, unscalable, the core failure mode of vibe coding).
