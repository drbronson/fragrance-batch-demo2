# Sprint 003 Requirements — Polish & Demo-Ready

## What We're Building

The final layer that turns a working internal tool into a demo-ready product. Dashboard with stats, dark theme matching the architecture diagram aesthetic, DocuSign e-signature integration replacing the button-click approvals, and a screen recording walkthrough to show prospective clients.

## Why

Sprint 002 proved the system works. Sprint 003 makes it look and feel like a product. The dashboard gives stakeholders at-a-glance awareness. The dark theme matches the professional aesthetic of the architecture diagram — so when you open the diagram and the app side by side, they feel like one product. DocuSign replaces "Click to Approve" with actual legally-binding Part 11 e-signatures. The screen recording is the asset you email to former COTY contacts.

## User Stories

1. **As a QA manager**, I see a dashboard when I log in: batch counts by status, recent batches, IFRA alerts.
2. **As any user**, the app has a consistent dark theme (slate-950 background, cyan/emerald/violet accents matching the architecture diagram).
3. **As a QA reviewer**, when I approve a batch, I'm redirected to DocuSign to apply my e-signature.
4. **As a QA manager**, I receive a notification when a batch reaches my review queue.
5. **As a founder**, I have a 90-second screen recording walking through the full workflow: create formula → create batch → compound → QC → IFRA → review → release.

## Out of Scope

- Email notifications (post-MVP)
- Role-based access control (post-MVP)
- Multi-tenancy (post-MVP)
- Mobile responsiveness beyond basic (desktop-first for manufacturing floor)
- Offline mode (post-MVP)

## Dependencies

- Sprint 002 complete
- DocuSign developer account (free sandbox)
- Screen recording tool (OBS, Loom, or OS-native)
