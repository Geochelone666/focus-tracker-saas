# Focus 2.0 — Director release gate decision (2026-12-19)

**Review target:** `release/f2-candidate@b8eded3e98e5a78df73f0a844529da6b01308af9` (PR #99).  
**Decision:** **CONDITIONAL / NOT RELEASE-ACCEPTED**. This document is an independent release-gate review, not a deployment authorization.

## Verified evidence

- GitHub API reports PR #99 **draft**, mergeable, with mergeability state `clean`. Mergeability is not release acceptance.
- Exact SHA `b8eded3` has successful GitHub checks `ci`, `mobile`, `postgres-calendar`, `e2e`, and Vercel Preview Comments. GitHub combined commit status reports Vercel deployment success. The CI runs use disposable/fixture infrastructure; they do not establish production schema compatibility or two real hosted GoTrue identities.
- The candidate contains **40** numbered SQL migration files, including `20261219000000_restrict_push_device_trigger_execution.sql`. Its SQL revokes direct trigger-function EXECUTE from `PUBLIC`, `anon`, `authenticated` and grants it to `postgres`, `service_role`. The regression `supabase/tests/push_trigger_privileges.sql` verifies privilege denial, trigger presence, and an authenticated owner hitting the ten-device limit; `scripts/postgres-calendar-concurrency.mjs` invokes it.
- The existing hosted read-only worksheet records **17** migration registry rows. These are *not* reconciled to the 40-file candidate; 17 versus 40 alone is not proof of missing SQL effects. Historical aliases, operational scripts, and remote-only rows need effect/provenance review.
- The Preview was previously observed to use the production-linked Supabase project without the candidate Smart Calendar RPC schema. The Smart Calendar feature flag must remain **off** on that binding.

## Release blockers and owners

| Gate | Evidence needed | Responsible review | Status |
| --- | --- | --- | --- |
| #55 migration provenance | Complete 17-row hosted registry to 40-file mapping, object/ACL comparisons, reviewed disposable reconciliation rehearsal | Backend + Architecture + independent QA | BLOCKED |
| #74 contract and data integrity | Independent sign-off for version/provenance/fingerprint semantics, concurrent writes and CAS undo | Backend + Algorithm + QA | BLOCKED |
| Hosted owner isolation | Two **real non-production GoTrue accounts** on an isolated hosted project; direct PostgREST/RLS checks and confirm/reload/undo; preserve redacted receipts | Backend + QA | BLOCKED |
| Preview/UX | Branch-scoped isolated Supabase target, correct migrations, explicit flag, desktop/390px keyboard and screen-reader inspection | Frontend + Design + QA | BLOCKED |
| Privacy/operations | Hosted OTP delivery, export/deletion verification, retention/backup restore, physical-device checks | QA + Architecture | BLOCKED |

## Scope decision

External Google/Outlook busy-event ingestion is **Phase 4**, not a Smart Calendar v0.1 acceptance blocker. The UI must disclose the blind spot; its notice is covered by the candidate's 390px browser regression. Synthetic estimator accuracy and synthetic scheduler timings are *engineering evidence*, not claims of real-user personalization effectiveness.

## Next safe actions

1. Review and reconcile the **40-file** candidate against the 17 hosted registry rows and live SQL object effects. Keep the remote project read-only.
2. Prepare the isolated hosted acceptance matrix, including token expiry, owner isolation, idempotent confirmation, stale revision, concurrent mutation, and undo replay. Do not use production accounts or fixtures.
3. Require separate approval for any nonzero-cost Supabase branch/project. No branch was provisioned by this review.
4. After independent review, update #55 and #74 with actual test receipts, exact SHAs, and remaining defects. Do not merge PR #99, enable experimental flags on the production-linked Preview, or run production migrations based only on CI green.

**No production writes, merge, deployment, or Supabase feature-flag changes are authorized by this review.**
