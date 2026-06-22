# Sprint 001 Acceptance Criteria

## Done = All of These Pass

### 1. Material CRUD
- [ ] Navigate to `/materials` → see list of seeded materials (8 items).
- [ ] Type "Linalool" in the search bar → list filters to Linalool only.
- [ ] Click "New Material" → form opens.
- [ ] Fill in all fields for a new material (e.g., "Citronellol") → submit → appears in list.
- [ ] Click a material → detail page shows all fields (INCI, CAS, IFRA cat, limit %, allergen status, COA specs).
- [ ] Click "Edit" → change IFRA limit from 4.8 to 4.2 → save → detail page shows 4.2.

### 2. Formula Builder
- [ ] Navigate to `/formulas` → see empty list (or seeded formula if created).
- [ ] Click "New Formula" → Step 1: enter name "Coastal Cedar EDT — Men's", description, carrier, 500kg batch weight, 12% oil load.
- [ ] Step 2: Add 8 ingredients. For each: search material by name, enter amount in kg.
- [ ] Auto-calculated percentages are shown and correct: Linalool at 12kg = 2.40% of total (12/500*100) and 20.00% of oil (12/(500*0.12)*100).
- [ ] Submit → formula appears in list.
- [ ] Click formula → detail page shows all 8 ingredients with calculated percentages.

### 3. IFRA Compliance Table
- [ ] On the formula detail page, see the IFRA compliance table.
- [ ] All 8 materials show: INCI name, IFRA Category, Limit %, Actual %, Result.
- [ ] All 8 results = PASS (the mock formula is within IFRA limits).
- [ ] Change one ingredient amount to intentionally exceed the IFRA limit (e.g., D-Limonene to 15kg = 3.0%, which exceeds the 2.0% Cat 4 limit).
- [ ] Re-run IFRA check → D-Limonene shows FAIL with a red banner.

### 4. Auth
- [ ] Navigate to `/login` → see email/password form.
- [ ] Create account → redirected to dashboard.
- [ ] Log out → redirected to login.
- [ ] Unauthenticated access to `/materials` → redirected to login.

### 5. Technical
- [ ] `npx next build` succeeds with no errors.
- [ ] No TypeScript errors (`npx tsc --noEmit`).
- [ ] Supabase connection works (materials query returns data).
- [ ] `validate_ifra_batch()` function returns correct results when called via RPC.
