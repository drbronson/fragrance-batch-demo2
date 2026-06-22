# Risks & Mitigations

*Each risk has a severity (LOW / MEDIUM / HIGH / CRITICAL) and a mitigation.*

---

## RISK-001: Supabase Free Tier Limits
**Severity:** MEDIUM
**Description:** Supabase free tier caps at 500MB database, 1GB storage, 50K rows/month. A fragrance manufacturer with 500+ batches/year could hit row limits.
**Mitigation:** Free tier is sufficient for demo and first client pilot. Upgrade to Pro ($25/month) before hitting limits. Monitor row count in dashboard.
**Status:** ACCEPTED — not a blocker for MVP.

---

## RISK-002: DocuSign API Complexity
**Severity:** MEDIUM
**Description:** DocuSign API requires OAuth 2.0 setup, envelope template configuration, webhook handling, and proper Part 11 compliance documentation. Learning curve is non-trivial.
**Mitigation:** Sprint 003 only. The first two sprints prove the core value (IFRA table, batch flow) without DocuSign. If DocuSign integration proves too complex, replace with simpler status-based "approval" buttons for demo purposes. DocuSign is nice-to-have for a paying client, not required for demo conversion.
**Status:** DEFERRED to Sprint 003.

---

## RISK-003: IFRA Amendment Data Currency
**Severity:** LOW
**Description:** IFRA standards update periodically (49th Amendment is current). Material limits must stay current or the validation engine produces false results.
**Mitigation:** IFRA limits are stored in the `materials` table, editable via the UI. No hard-coded limits. The IFRA amendment cascade engine (Post-MVP) will automate impact analysis when limits change. For MVP, manual update is acceptable.
**Status:** ACCEPTED — manual update for MVP.

---

## RISK-004: Single Developer Bandwidth
**Severity:** HIGH
**Description:** Solo founder must handle architecture, development, testing, deployment, sales, and client communication. Burnout or context-switching can stall the project.
**Mitigation:** The architect-builder method reduces development time by keeping builder context clean and sprint scope tight. Sales pipeline is warm referrals (COTY network), minimizing cold-outreach time. Three-sprint MVP is achievable in 2–3 weeks part-time.
**Status:** ACCEPTED — structure mitigates but does not eliminate.

---

## RISK-005: No COTY Non-Compete (Verified)
**Severity:** LOW
**Description:** User has been away from COTY long enough that no non-compete applies. Verified verbally. No written verification on file.
**Mitigation:** Document the verification. If any doubt, review COTY employment agreement before first client contact. This risk is considered closed.
**Status:** CLOSED — user confirms no non-compete.

---

## RISK-006: Client Adoption — Paper-to-Digital Resistance
**Severity:** MEDIUM
**Description:** Fragrance manufacturers have run on paper batch cards for decades. Operators may resist digital entry. The demo must prove the system is faster than paper, not just more compliant.
**Mitigation:** The compounding step entry UI must be optimized for speed — barcode scanning for material IDs, auto-populated target weights, single-tap "actual = target" for in-tolerance steps. The IFRA table is the "aha" moment; the compounding UI is the "will they use it" moment.
**Status:** MONITORED — design must prioritize operator UX.

---

## RISK-007: No Offline Mode
**Severity:** LOW
**Description:** Supabase requires internet connectivity. Manufacturing floors sometimes have poor connectivity.
**Mitigation:** For MVP, assume the compounding station has Wi-Fi. Post-MVP, consider a local-first architecture (SQLite + sync). Not a blocker for demo.
**Status:** ACCEPTED — MVP scope.
