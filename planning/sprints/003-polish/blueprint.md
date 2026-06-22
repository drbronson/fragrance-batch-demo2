# Sprint 003 Blueprint — Polish & Demo-Ready

## Files to Create/Modify

```
src/
├── app/
│   ├── layout.tsx                    # MODIFY: add dark theme class
│   ├── page.tsx                      # MODIFY: dashboard with stats
│   ├── dashboard/
│   │   └── page.tsx                  # Full dashboard (or use root page)
│   └── batches/
│       └── [id]/
│           ├── review/page.tsx       # MODIFY: DocuSign redirect flow
│           └── export/route.ts       # IMPLEMENT: audit PDF generation
│
├── components/
│   ├── dashboard/
│   │   ├── StatsCards.tsx            # Batch counts, IFRA violations
│   │   ├── RecentBatches.tsx         # Last 10 batches
│   │   └── IFRAAlertList.tsx         # Batches with IFRA warnings/failures
│   └── batch/
│       └── ReviewFlow.tsx            # MODIFY: DocuSign button + callback
│
├── lib/
│   ├── docusign/
│   │   └── client.ts                 # DocuSign API wrapper
│   └── pdf/
│       └── generate-audit-package.ts # PDF generation (stub or basic)
│
├── app/
│   └── api/
│       └── docusign/
│           ├── callback/route.ts     # DocuSign webhook handler
│           └── status/route.ts       # Envelope status check
```

## Dark Theme Implementation

Match the `architecture-diagram.html` aesthetic:

```css
/* tailwind.config.ts */
colors: {
  background: '#020617',   // slate-950
  surface:    '#0f172a',   // slate-900
  border:     '#1e293b',   // slate-800
  muted:      '#475569',   // slate-600
  accent: {
    cyan:     '#22d3ee',   // materials, frontend
    emerald:  '#34d399',   // pass, approved, released
    violet:   '#a78bfa',   // audit, search
    amber:    '#fbbf24',   // warning, pending
    rose:     '#fb7185',   // fail, rejected, blocked
  }
}
```

Apply to shadcn/ui via CSS variables in `globals.css`.

## Dashboard Components

### StatsCards.tsx
Three cards:
1. **Batches This Month** — count of batches created in current month.
2. **Pending Review** — count of batches in qa_review or supervisor_review.
3. **IFRA Alerts** — count of batches with IFRA FAIL or WARNING in ifra_checks.

### RecentBatches.tsx
Table: Batch Number | Formula Name | Status | Created Date. Last 10. Click row → batch detail.

### IFRAAlertList.tsx
Table: Batch Number | Material Name | Limit % vs Actual % | Result (FAIL/WARNING).

## DocuSign Integration

### Setup (Manual — not in code)
1. Create DocuSign developer account (demo.docusign.net).
2. Create an integration key (IK) in DocuSign Admin.
3. Generate RSA keypair for JWT grant.
4. Store credentials in `.env.local`:
   ```
   DOCUSIGN_INTEGRATION_KEY=...
   DOCUSIGN_USER_ID=...
   DOCUSIGN_ACCOUNT_ID=...
   DOCUSIGN_PRIVATE_KEY=...
   DOCUSIGN_BASE_URL=https://demo.docusign.net/restapi
   ```

### Flow
1. User clicks "Approve with DocuSign" on batch review page.
2. Server creates a DocuSign envelope with:
   - Document: generated batch record PDF (title page with batch number, formula, date).
   - Signer: current user's email (from Supabase Auth).
   - Signing tabs: signature + date.
   - Callback URL: `/api/docusign/callback`.
3. User is redirected to DocuSign signing ceremony.
4. After signing, DocuSign calls the webhook.
5. Webhook verifies signature, updates `batches.status` per the state machine, logs to `audit_log`.

### Fallback
If DocuSign setup is too complex for the demo, keep the button-click approvals from Sprint 002 as the primary flow and add the DocuSign button as a "coming soon" or demo-only integration.

## Build Order

1. Apply dark theme (tailwind config + globals.css).
2. Build dashboard page with stats, recent batches, IFRA alerts.
3. Set up DocuSign sandbox account.
4. Build DocuSign client wrapper (`lib/docusign/client.ts`).
5. Build envelope creation endpoint.
6. Build callback webhook handler.
7. Modify ReviewFlow to offer DocuSign button.
8. Canary test: approve a batch via DocuSign → verify webhook updates status.
9. Record 90-second walkthrough.
