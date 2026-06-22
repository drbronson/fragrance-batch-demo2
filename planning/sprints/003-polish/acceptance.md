# Sprint 003 Acceptance Criteria

## Done = All of These Pass

### 1. Dark Theme
- [ ] App renders with slate-950 background, matching the architecture diagram.
- [ ] shadcn/ui components use the dark theme color tokens (cyan, emerald, violet, amber, rose).
- [ ] Text is readable (white on dark background, proper contrast).
- [ ] Status badges use the correct accent colors per status.

### 2. Dashboard
- [ ] Navigating to `/` shows the dashboard (or `/dashboard`).
- [ ] Stats cards show accurate counts: total batches, pending review, IFRA alerts.
- [ ] Recent batches table shows last 10 batches with status badges.
- [ ] IFRA alerts table shows batches with FAIL or WARNING results.

### 3. DocuSign Integration (or Fallback)
- [ ] DocuSign sandbox account created and credentials stored.
- [ ] On batch review page, "Approve with DocuSign" button is present.
- [ ] Clicking it: if DocuSign is configured, user is redirected to signing ceremony.
- [ ] After signing, webhook updates batch status.
- [ ] If DocuSign is NOT configured (demo fallback), clicking the existing "Approve" button works as in Sprint 002. No broken flows.

### 4. Screen Recording
- [ ] 90-second walkthrough recorded.
- [ ] Covers: log in → dashboard → create material → build formula → IFRA table → create batch → compound → QC → review → release.
- [ ] IFRA table shown with PASS/FAIL/WARNING results.
- [ ] Immutability demonstrated: attempt to edit released batch is blocked.
- [ ] File saved and ready to share.

### 5. Technical
- [ ] `npx next build` succeeds.
- [ ] No TypeScript errors.
- [ ] No console errors on any page.
- [ ] Dark theme applied consistently across all pages.
