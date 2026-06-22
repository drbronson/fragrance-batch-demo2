# Sprint 001 Requirements — Foundation

## What We're Building

The data foundation of the fragrance batch record system. Users can create and manage raw materials with IFRA compliance data, build formulas by selecting materials and setting amounts, and see a live IFRA compliance table that validates every material against its IFRA category limit.

## Why

Before we can build the batch workflow (Sprint 002), we need the material and formula infrastructure to exist. The IFRA compliance table is the "money shot" — it's the screen that converts a QA manager from skeptical to "I need this."

## User Stories

1. **As a QA manager**, I can add a new raw material with its INCI name, CAS number, supplier, IFRA category, IFRA limit percentage, and allergen status.
2. **As a QA manager**, I can search materials by INCI name or CAS number.
3. **As a QA manager**, I can edit a material's IFRA limit if an amendment changes it.
4. **As a formulator**, I can create a new formula with a name, description, carrier, total batch weight, and fragrance oil load percentage.
5. **As a formulator**, I can add ingredients to a formula by searching for materials and entering the amount in kilograms.
6. **As a formulator**, I can see auto-calculated percentages (percent of total batch, percent of fragrance oil) for each ingredient.
7. **As a QA manager**, I can view a formula's IFRA compliance table showing every material, its IFRA category, its limit percentage, its actual percentage in the formula, and a PASS/FAIL/WARNING result.

## Out of Scope

- Batch creation and compounding (Sprint 002)
- QC results entry (Sprint 002)
- e-Signature workflow (Sprint 003)
- Dashboard with stats (Sprint 003)
- DocuSign integration (Sprint 003)
- Dark theme (Sprint 003)
- Supplier management UI (suppliers can be entered as text for now)

## Dependencies

- Supabase project created (free tier)
- Database schema deployed (run the SQL from `mvp-stack.md` §1.1)
- Next.js project initialized with shadcn/ui
- Supabase client configured in the app
