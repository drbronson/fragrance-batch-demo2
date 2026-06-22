# Architecture Overview

## System Diagram

Open `architecture-diagram.html` in a browser for the visual diagram. This document describes the logical architecture.

## System Architecture

```
[Browser] ──→ [Vercel] ──→ [Next.js 14 App Router]
                                 │
                    ┌────────────┼────────────┐
                    │            │            │
              [Supabase]   [Supabase]    [DocuSign API]
              (PostgreSQL)  (Storage)     (e-Signatures)
                    │            │
              [RLS + Triggers]  [CoA PDFs]
```

## Component Responsibilities

| Component | Role |
|---|---|
| **Next.js 14** | Server-rendered UI (App Router) + API Routes + Server Actions for data mutations |
| **Supabase PostgreSQL** | Primary database. All business data, audit log, IFRA validation function. RLS enforces access. Triggers enforce immutability. |
| **Supabase Auth** | User authentication (email/password + magic link). Integrated with RLS. |
| **Supabase Storage** | CoA PDFs and batch record documents. Versioned buckets. |
| **DocuSign API** | e-Signature workflow for batch release. Pay-per-envelope. |
| **Vercel** | Hosting and CDN. Free tier. |

## Data Flow

1. User authenticates via Supabase Auth.
2. Next.js server components fetch data from Supabase PostgreSQL via `@supabase/ssr`.
3. Mutations (create material, update batch) go through Next.js Server Actions or API Routes.
4. Server Actions call Supabase client with RLS-enforced queries.
5. Database triggers automatically log status changes to `audit_log`.
6. `validate_ifra_batch()` function runs material-vs-limit checks as a set operation.
7. Batch release triggers DocuSign envelope creation (Sprint 003).
8. Audit packages are generated server-side (Post-MVP).

## Key Design Decisions

- **No ORM.** Direct Supabase client with generated TypeScript types. Simpler, faster, no abstraction leaks.
- **State machine in database.** `batches.status` column + triggers. Application code reads state, does not manage it.
- **Single-org MVP.** No organization/tenant concept. All authenticated users share the same data. Add multi-tenancy post-MVP.
- **No external workflow engine.** Status transitions are simple enough for database constraints + application logic.
