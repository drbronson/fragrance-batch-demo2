# Sprint 001 Blueprint — Foundation

## Files to Create

```
src/
├── app/
│   ├── layout.tsx                    # Root layout with Supabase provider
│   ├── page.tsx                      # Dashboard (placeholder for now)
│   ├── (auth)/
│   │   └── login/page.tsx            # Supabase Auth login page
│   ├── materials/
│   │   ├── page.tsx                  # Material list with search bar
│   │   ├── [id]/page.tsx             # Material detail (read-only)
│   │   ├── new/page.tsx              # Add new material form
│   │   └── edit/[id]/page.tsx        # Edit material form
│   └── formulas/
│       ├── page.tsx                  # Formula list
│       ├── [id]/page.tsx             # Formula detail + IFRA compliance table
│       └── new/page.tsx              # Formula builder (multi-step)
│
├── components/
│   ├── ui/                           # shadcn/ui components (button, card, table, badge, tabs, form, input, select, dialog)
│   ├── materials/
│   │   ├── MaterialSearch.tsx        # Debounced search input
│   │   └── MaterialForm.tsx          # Add/edit material form
│   └── formulas/
│       ├── FormulaBuilder.tsx        # Multi-step formula creation
│       ├── IngredientRow.tsx         # Single ingredient with material autocomplete
│       └── IFRAComplianceTable.tsx   # The money shot
│
├── lib/
│   ├── supabase/
│   │   ├── client.ts                 # Browser client
│   │   └── server.ts                 # Server client
│   ├── db/
│   │   ├── materials.ts              # Material CRUD queries
│   │   └── formulas.ts               # Formula + ingredient queries
│   └── utils.ts                      # Formatters
│
├── types/
│   └── database.ts                   # Generated Supabase types
│
└── supabase/
    └── seed.sql                      # 8 materials from mock-data.json
```

## Database Setup (Before Code)

1. Create Supabase project on supabase.com (free tier).
2. Run the full schema SQL from `mvp-stack.md` §1.1.
3. Run RLS policies from `mvp-stack.md` §2.
4. Run PostgreSQL functions (`validate_ifra_batch`, `log_batch_status_change`, `prevent_released_batch_edit`) from `mvp-stack.md` §3.
5. Run triggers from `mvp-stack.md` §3.
6. Seed the 8 materials from `mock-data.json`.

## Component Design

### MaterialSearch.tsx
- Debounced input (300ms) that queries `materials` table by INCI name or CAS number.
- Renders results as a dropdown with INCI name + CAS number + supplier.
- Used by both the materials list page and the formula builder's ingredient autocomplete.

### MaterialForm.tsx
- Form fields: INCI name, CAS number, type (select: synthetic/natural/captive), supplier name (text), IFRA category (select: 1-11), IFRA limit percent (number), is allergen (checkbox), allergen annex ref (text), COA specs (gcms purity min, density min/max, RI min/max).
- Create mode: POST to Supabase. Edit mode: PATCH.
- Validation: INCI name required, IFRA category required, IFRA limit must be 0-100.

### FormulaBuilder.tsx
- Step 1: Formula metadata (name, description, carrier, total batch weight, oil load %).
- Step 2: Add ingredients. Each ingredient row has: material autocomplete (MaterialSearch), amount in kg. Auto-calculated percentages shown in real time.
- Submit: Creates formula + formula_ingredients rows in a Supabase transaction.

### IFRAComplianceTable.tsx
- Takes a `formulaId` (or later, `batchId`).
- Calls `validate_ifra_batch()` RPC (for formulas, we'll use a variant or compute client-side for now).
- Renders a table: Material Name | IFRA Cat | Limit % | Actual % | Result.
- Result badge: PASS = emerald, WARNING = amber (within 10% of limit), FAIL = red.
- If any FAIL, shows a red banner: "IFRA VIOLATION — cannot proceed to release."

## Build Order

1. Supabase setup + schema deployment + seed data.
2. Generate TypeScript types.
3. Supabase client setup (`lib/supabase/`).
4. Auth login page.
5. Root layout with auth provider.
6. Materials list page + search.
7. Material create/edit form.
8. Formulas list page.
9. Formula builder (create new formula + add ingredients).
10. Formula detail page + IFRA compliance table.
11. Seed the "Coastal Cedar EDT" formula via the UI.
12. Run IFRA validation → verify 8/8 materials PASS.
