# Focus 2 roadmap status — 2026-11-27

The supplied roadmap is staged by acceptance evidence. This is a status ledger,
not a claim that implementation or synthetic tests complete the whole roadmap.
The original attachment ends midway through Phase 6. At the user's request, the
[supplemental delivery plan](focus2-next-plan.md) now specifies the subsequent
trial, privacy, mobile and public-release work; it is separate from the source.

| Phase | Current evidence | Remaining completion prerequisites |
|---|---|---|
| 0: safety/integration | Integrated application at `9649759`, 612 unit/action tests in 58 files, SQL migration regressions, real PostgreSQL concurrency, fixture browser workflow, exact-commit GitHub CI and Vercel Preview | Complete hosted registry/schema evidence for #55, two real GoTrue identities, independent contract/security/design agreement for #74 |
| 1: usable Smart Calendar | Experimental real-data preview, selection/edit/confirm/reload/undo, day comparison, versioned locks, persisted work hours and draft metadata; default flag off | Resolve remaining protocol/authority gaps below, independent acceptance and hosted end-to-end verification |
| 2: execution/plan feedback | Experimental calendar execution entry, unfinished/interrupted block review, saved remaining estimate/resume context, CAS edits, pagination and mobile browser workflow on `feat/f2-execution-recovery`; reuses V1 focus accounting | Automatic remaining-day suggestions, integration of remaining estimates into planning, and genuine user-journey acceptance; not release-accepted |
| 3: personalization | Pure historical estimator/evaluation helpers and synthetic benchmarks exist | Authorized sufficient real pilot data, repeatable improvement over baseline; no production personalization enabled |
| 4: external integrations | No Google/Outlook calendar connection delivered | OAuth application configuration, authorized test calendars, owner-isolated read-only sync/revocation testing; writeback remains separately opt-in |
| 5: advanced planning/AI | Baseline deterministic scheduling and existing scoped AI/MCP entrypoints | Evidence-driven splitting/dependencies/capacity work after stable earlier stages; optional AI must not become a hard dependency |
| 6: maturity | Guided onboarding, CSV and experimental account JSON export, atomic connection revocation/reminder pause, confirmed password/email/TOTP account deletion with fixture coverage | Hosted onboarding/export/deletion acceptance, OTP template and delivery, OAuth identity linkage, additional MFA methods, backup recovery and real-device acceptance |

## Current candidate and release conditions

`release/f2-candidate` assembles the verified application through
[#98](https://github.com/Geochelone666/focus-tracker-saas/pull/98) for one review
against `main`. The feature PRs retain their individual changes and test history. Follow-up
PRs #100 and #101 are merged into this candidate: a read-only hosted
identity/SELECT checker and accurate paused-session recovery feedback, with
mixed focus/break regression coverage.

The source application commit `9649759` passed GitHub `ci`, `e2e`, `mobile`
and `postgres-calendar`, plus Vercel Preview. The fixture browser run covered
390px onboarding, schedule confirmation and undo, recovery, export, privacy
controls and email/TOTP deletion. It included one-time email code consumption
and a simulated lost deletion response. The offline preflight validated all
39 local filenames. Follow-up source `292ffbb` also passed all four GitHub
checks and Vercel Preview. The two-session checker has only run against offline
fixtures; the hosted migration registry has not been read.

| Release condition | Current evidence | Next required result |
| --- | --- | --- |
| #55 migration reconciliation | Read-only registry and schema queries in #87; complete disposable PostgreSQL replay and regressions | Intended project's complete registry and schema inventory, reviewed mapping and disposable reconciliation rehearsal |
| #74 contract agreement | Mapping in #85; guarded writes, error categories and engine/oracle regressions | Independent agreement on version/provenance and fingerprint semantics, plus hosted two-user acceptance |
| Hosted privacy | Mocked GoTrue boundaries and real fixture cascade deletion, including a preserved second account | Dedicated hosted test account, real OTP template/delivery and provider/MFA verification, actual backup/log retention |
| Devices and operations | Chromium 390px workflow and mobile build/export checks | Physical-device receipt and recovery rehearsal |

The Supabase browser session was still on its sign-in page during the
2026-11-27 check. Vercel Preview build success is recorded separately from the
authenticated application and hosted-schema acceptance above. Existing
experimental switches retain their defaults in source.

Keyboard navigation now has a first-focus “Skip to content” link that uses a
native fragment target, including before hydration or with JavaScript disabled.
The next Tab enters page content. Main navigation marks exact pages with
`aria-current="page"` and nested locations with `aria-current="location"`;
task detail routes belong to Inbox. Browser regressions cover signed-out and
authenticated keyboard use, the no-JavaScript 390px bypass link, and Calendar
and Settings subpages. This is a keyboard baseline, not a screen-reader or
physical-device acceptance receipt.

## Contract and hosted evidence

GitHub API access is available. Issue [#74](https://github.com/Geochelone666/focus-tracker-saas/issues/74)
is OPEN, labelled **INTERFACE BASELINE / NOT RELEASE-ACCEPTED** in its body. The
algorithm [handoff](https://github.com/Geochelone666/focus-tracker-saas/issues/74#issuecomment-6620762535)
and backend [handoff](https://github.com/Geochelone666/focus-tracker-saas/issues/74#issuecomment-6620792042)
ask for explicit agreement and independent review. They do not supply final
acceptance. The user's later PR/merge authorization remains valid; old issue
statements are not a reason to ask for that authorization again.

Concrete remaining boundary work from that comparison:

- Preview uses the canonical adapter and engine output. The staging overload now
  persists `schema_version`, `input_fingerprint`, parent plan and work revision.
  The fingerprint is provenance supplied with the preview, not server-attested
  authority. Independent agreement on that mapping remains outstanding.
- Work hours are now owner-scoped, persisted and versioned. The new UI drafts
  validate that revision at stage and confirmation, including change-and-change-
  back. Legacy drafts validate current saved windows but have no original work
  revision. External fixed events and weekly exceptions are not ingested.
- Accepted provenance is reconstructed from unchanged rows in a bounded receipt
  scan. The current snapshot UUID represents the assembled snapshot; that
  representation needs explicit agreement with the accepted-version semantics.
- Legacy direct writes remain granted for compatibility. They are serialized
  during confirmation but can intentionally overlap after it; revoking permissions
  requires the documented client compatibility review, not a blind migration.
- SQL identities are not GoTrue sessions. Neither local two-owner RLS tests nor
  fixture HTTP authentication establishes hosted two-user login acceptance.

Issue [#55](https://github.com/Geochelone666/focus-tracker-saas/issues/55) is OPEN.
Its handoff reports 25 main files and 17 remote registry rows with no exact version
matches at inspection. This does not mean their SQL effects are absent. The
[worksheet](f2-migration-worksheet.md) records the earlier 33-file integration
snapshot and keeps unknown mappings blocked. The current candidate contains
39 migration files, including 14 additive SQL files relative to `main@442840b`. A complete sanitized registry and schema-only
snapshot is needed before a reviewed disposable reconciliation rehearsal.

## Historical delivery blocker

The original cloud environment rejected GitHub API requests while Git transport
and public HTML remained available. Local GitHub API access was restored on
2026-11-14. The current stack has completed remote CI and Preview builds.
Hosted Supabase metadata, real test-login bindings and independent acceptance
remain outstanding.

The independent [execution recovery increment](f2-execution-recovery.md) is stacked
on that integration branch and kept behind its own default-off flag. Its additive
migration is file 34; the earlier 33-file worksheet intentionally describes the
Phase 0 integration snapshot, not the newer Phase 2 branch. The new local tests
provide implementation evidence, not a substitute for the remaining gates above.

The [work-hours increment](f2-work-hours.md) is stacked next on
`feat/f2-authoritative-work-hours`, with migration file 35. It closes the
client-only work-window authority gap for the new preview workflow. These local
implementation updates do not change the hosted access or review prerequisites.

The independent [account-export increment](f2-account-export.md) is stacked on
`feat/f2-account-data-export`, with migration file 36 and its own default-off flag.
Recovery-to-rescheduling still needs separate task-estimate and future-block-length
semantics: using `remaining_minutes` to overwrite the existing `estimated_minutes`
would change the planned-vs-actual baseline. That model change has not been hidden
inside this export work or claimed as complete.

Export review found numeric segment pagination could omit records after IDs were
cast to text. The additive correction on `fix/f2-export-segment-pagination`
(migration 37) restores native ordering. The regression demonstrates 196/206
records with the old function and all 206 after correction, across page sizes
100 and 7. Existing old-function exports should be regenerated. Hosted acceptance
and the rest of the roadmap remain outstanding.

The [first workflow guide](f2-first-workflow.md) is stacked on the export
pagination correction. It reuses existing task and focus data and adds no migration.
GitHub API access was restored on 2026-11-14 and stack review began in PRs
[#80 through #84](https://github.com/Geochelone666/focus-tracker-saas/pull/80).
Hosted migration reconciliation and independent release acceptance remain open.


## Privacy access controls

Settings now provides a confirmed account-scoped operation to revoke existing AI
keys and pause registered device reminders in one transaction. The invoker RPC
uses existing owner policies and privileges. Retrying preserves revocation times,
and a failure in either update rolls back the operation. Tasks and focus records
stay accessible. Requests and notifications already in flight may finish.

Migration `20261126000000_privacy_access_controls.sql` brings the integrated
migration set to 39 files. This increment completes connection controls within
Phase 6A. Account deletion implementation is recorded below; backup retention
verification and hosted privacy acceptance remain open.


The [account deletion increment](f2-account-deletion.md) adds explicit confirmation,
password reauthentication, MFA assurance checks and server-only GoTrue deletion.
Its SQL fixture checks cascades across every owned collection and preservation
of a second account. It adds no migration. The deletion form now supports an owned TOTP authenticator challenge. Hosted
GoTrue/TOTP, additional MFA methods and backup-retention acceptance remain open.


Account deletion also supports verification through the signed-in owner's email.
The server disables signup, verifies the returned owner and retains the
authenticator challenge. Local email fixtures cover sending, wrong codes and
MFA. Hosted OTP template/delivery, provider linkage and additional MFA methods
remain release prerequisites.


## Fresh hosted read-only evidence — 2026-12-19

A new read-only inspection of the intended active Supabase project was completed
on 2026-12-19. The migration registry export returned **17 rows** and explicitly
reported a complete inventory (row-level security did not filter the registry
query). This is newer evidence than the 2026-11-27 worksheet, which had no live
registry access. It does not make the migration set reconciled: the candidate
contains 39 local migration files, and the six Focus V1 timestamp aliases listed
in #55 remain only part of the mapping. The remaining registry entries and all
historical filename relationships still require SQL-effect verification; do
not infer applied state from a similar name.

A separate catalog count query observed 11 public relations, 117 columns, 75
constraints, 29 indexes, 20 policies, 21 public routines and 6 non-internal
triggers. These are object counts only, not a full definition-by-definition
comparison with a disposable replay. No application rows were read or exported.

The hosted schema currently exposes the existing guarded schedule edit routine
and schedule revision column, but the Smart Calendar batch, confirmation and
undo RPCs queried for this audit were not present. Those features therefore
remain unavailable in the hosted project. The candidate's additive migrations
must not be applied until the complete registry mapping, schema-effect review
and disposable reconciliation rehearsal are approved. No migration repair,
SQL DDL, production write or deployment was performed during this inspection.


## Fresh hosted migration reconciliation — 2026-12-19

The connected Supabase project was read directly. Its complete migration registry contains 17 rows; the integrated candidate has 39 local migration files (14 additions relative to main). The full 17-row mapping and object-level observations are recorded in [the refreshed migration worksheet](f2-migration-worksheet.md). This replaces the older November statement that live registry metadata was unavailable.

The key release finding is now concrete: the hosted schema contains the legacy Focus V1, integration and mobile-push surfaces, but it does **not** contain the 14 candidate-only migrations for Smart Calendar batch/ledger/confirm/undo, write serialization, preview snapshots, locks, execution recovery, persisted work hours, account export, monotonic revisions or privacy connection revocation. The queried RPCs, tables and columns are absent. The existing `schedule_revision` function is still timestamp-only, not the monotonic candidate implementation. Do not expose the new application workflows against this hosted schema and do not apply migrations until reconciliation and independent two-user acceptance pass.

The registry also includes three rows with no standalone local migration file (`restrict_push_device_trigger_execution`, `enable_mobile_push_scheduler_extensions`, and `enable_focus_expired_countdown_cron`), plus two catch-up rows that may have been folded into one committed migration. Conversely, foundational, AI-integration and mobile-push local files have live effects but no exact registry row provenance. Treat this as migration-history drift requiring a disposable rehearsal, not evidence that all old SQL must be replayed.

The read-only audit observed 11 public relations, 117 columns, 75 constraints, 29 indexes, 20 policies, 21 public routines and 6 non-internal triggers. It also verified the two existing cron jobs and `pg_cron` / `pg_net` extensions. No user data was read, and no production DDL, registry repair, deployment or writes were performed.


The live preview candidate now consumes up to 200 owner-scoped historical duration aggregates, grouped per completed task from completed focus sessions in the same account. The SQL snapshot returns only schedule ID, summed minutes, project/skill attribution and last completion time; it does not transfer raw notes or an unbounded session history. The adapter rejects foreign samples, excludes future/invalid observations, and feeds the existing deterministic estimator. Unit and SQL isolation regressions were added. This is candidate implementation only: the corresponding migration is not present in the hosted project, so production personalization remains off pending the existing release gates.


## Supabase advisor snapshot — 2026-12-19 (read-only)

Security and performance advisors were queried after the registry/schema inspection. No remediation was applied.

- `push_deliveries` has RLS enabled and no policies; catalog checks show no `SELECT` for `anon` or `authenticated`, consistent with the intended service-role-only queue.
- `integration_api` is a public `SECURITY DEFINER` RPC executable by `anon`. This is the documented bearer-token integration entrypoint, not an accidental browser session API. Its current body validates token shape/hash, revocation/expiry, per-minute rate limit, read/write scope and owner-scoped rows. Retain as an explicit exception and independently review before changing grants.
- GraphQL advisor reports table visibility for several public relations because the roles have table `SELECT` privileges. The inspected RLS policies are owner predicates (`auth.uid() = user_id`); anon-facing policies therefore evaluate false for an anonymous request. The advisor is a schema-discoverability warning, not proof of cross-user row disclosure. Keep the distinction explicit and test the GraphQL surface before tightening grants, because old clients may depend on current Data API privileges.
- `pg_net` is installed in `public` (security warning). Moving an extension can affect the existing cron dispatch command and requires a tested migration plan.
- Leaked-password protection is disabled in Auth settings (configuration item, not a SQL migration).
- Performance advisor reports 10 unindexed foreign keys across focus sessions, integration activity/tokens, projects, schedules and skills. No indexes were added; inspect table size, query plans and write overhead before adding covering indexes.

Remediation references: [RLS enabled without policy](https://supabase.com/docs/guides/database/database-linter?lint=0008_rls_enabled_no_policy), [extension in public](https://supabase.com/docs/guides/database/database-linter?lint=0014_extension_in_public), [anon SECURITY DEFINER execution](https://supabase.com/docs/guides/database/database-linter?lint=0028_anon_security_definer_function_executable), [unindexed foreign keys](https://supabase.com/docs/guides/database/database-linter?lint=0001_unindexed_foreign_keys), and [leaked password protection](https://supabase.com/docs/guides/auth/password-security#password-strength-and-leaked-password-protection).

## Candidate verification update — 2026-12-19 06:50 UTC

Candidate head `43391fe4556d86fda64b21e2e15479b8414569ca` passed all five exact-SHA GitHub checks in Actions run [50456397594](https://github.com/Geochelone666/focus-tracker-saas/actions/runs/50456397594): `ci`, `mobile`, `postgres-calendar`, `e2e`, and Vercel Preview integration check. The browser test now asserts the persistent external-calendar limitation notice on the 390px Smart Calendar route. The notice accurately states that Google/Outlook busy events are not ingested in v0.1 and asks users to check other calendars before confirming. Provider calendar sync remains Phase 4, not a v0.1 release blocker.

The candidate remains Draft PR #99 and default-off. This CI run replays the candidate migrations against disposable PostgreSQL 17 and exercises local two-identity SQL/RLS fixtures; it does not establish hosted GoTrue two-account acceptance. The connected production Supabase project remains unchanged: fresh read-only inspection still reports 17 migration registry rows and no candidate Smart Calendar ledger, confirmation/undo, lock or work-preference schema. The 39-file candidate migration set therefore remains unreconciled against hosted history. Do not enable the Preview flag while Preview is bound to the production-linked Supabase project.

No production DDL, migration registry repair, feature-flag change, merge or deployment was performed. Remaining gates: reviewed 39-file/17-row migration provenance plus disposable reconciliation rehearsal; independent Issue #74 contract/security/design acceptance; hosted two-owner GoTrue/PostgREST test; and branch-scoped isolated Preview acceptance.

## Exact candidate CI rerun — 2026-12-19 07:00 UTC

Candidate head `315306bc106dfc6f1f8c1f0d62b5d8679289698801` completed Actions run [50457098543](https://github.com/Geochelone666/focus-tracker-saas/actions/runs/50457098543) successfully. Jobs `ci`, `mobile`, `postgres-calendar`, and `e2e` all concluded `success`; the Vercel Preview integration check also succeeded. PR #99 remains Draft and default-off. This is disposable PostgreSQL 17 / CI evidence, not hosted GoTrue two-owner acceptance. Hosted production migration history remains 17 rows and does not contain the 14 Smart Calendar/other candidate migrations. No production changes, feature-flag changes, merge or deployment were performed.

The next migration work is a source/effect reconciliation, not registry repair. Fresh read-only SQL inspected the hosted definitions and ACLs for push, auth-trigger, integration and countdown routines plus both active cron job records. Details are in `docs/f2-migration-worksheet.md`.

