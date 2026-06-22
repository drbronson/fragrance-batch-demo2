# Permissions

## MVP Auth Model

Single-org, no multi-tenancy. All authenticated users have full access to all data.

**Supabase Auth:** Email/password + magic link.
**RLS Policies:** Authenticated users can SELECT, INSERT, UPDATE on all tables.
**Audit Log:** SELECT only. Inserts via trigger. No UPDATE/DELETE (enforced by trigger, not just RLS).

## Post-MVP (Not in Scope)

- Organization/tenant concept (`organizations` table, `organization_id` FK on all tables)
- Role-based access: Operator (compound only), QA (QC + review), Supervisor (approve), Admin (manage materials/formulas)
- RLS policies scoped by `organization_id`

## DocuSign Permissions

- API key stored in environment variables (`.env.local` for dev, Vercel env vars for prod)
- OAuth 2.0 token management via Supabase Edge Function or Next.js API Route
- No user-facing DocuSign credentials
