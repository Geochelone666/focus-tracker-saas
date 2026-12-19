# Focus 2.0 — Main vs Hosted Schema Effect Comparison

Date: 2026-12-19
Status: read-only hosted evidence; disposable PostgreSQL 17 replay verified.

## Exact validation evidence

- GitHub Actions run: https://github.com/Geochelone666/focus-tracker-saas/actions/runs/50545064451
- Tested source SHA: `154acdc1e6c2c6a8378f29d95e626b52f2e4ee19`.
- All five jobs passed: `ci`, `mobile`, `postgres-calendar`, `postgres-main-baseline`, and Chromium `e2e`.
- Main baseline replay: 25 migrations, 326 sanitized evidence records, SHA-256 `cb40c82846c98ed001c5fcb420102be818b74c635098a6012cd9b063ec3b9643`.
- Full candidate replay: 40 migrations, 455 sanitized evidence records, SHA-256 `ef656cae9b200eb7af136f2ccd201d8d780cc15e1d6eec1b0f73fc1f154962d6`.
- Fresh hosted read-only export: 332 sanitized evidence records.
- Artifacts: `f2-main-schema-evidence` and `f2-candidate-schema-evidence` in run 50545064451.

The exporter records catalog metadata and hashes only. It excludes extension-owned routines from application-routine comparison and does not read application rows, notes, push tokens, Vault values, or secrets.

## Main baseline vs hosted

| Evidence class | Main replay | Hosted | Result |
|---|---:|---:|---|
| Columns | 117 | 117 | Exact fingerprint match |
| Constraints | 75 | 75 | Exact fingerprint match |
| Indexes | 29 | 29 | Exact fingerprint match |
| RLS policies | 20 | 20 | Exact fingerprint match |
| Table ACL records | 33 | 33 | Exact fingerprint match |
| Schema ACL records | 9 | 9 | Exact fingerprint match |
| Triggers | 7 | 7 | Exact fingerprint match |
| Relations | 12 | 12 | One expected platform-fixture difference |
| Application routines | 22 | 22 | Same signatures; inspect ACL/hash notes below |
| Extensions | 2 | 8 | Supabase/platform and operational extensions differ |

The seven exact fingerprint matches cover columns, constraints, indexes, RLS policy definitions, anon/authenticated/service-role table grants, triggers, and `public`/`auth`/`focus_internal` schema ACLs.

The only relation fingerprint difference is `auth.users`: the disposable PostgreSQL fixture has RLS off, while hosted Supabase manages this table with RLS on. The application trigger definition is present in both. This is a platform-fixture difference, not a missing public application relation.

`focus_internal.complete_expired_countdowns(integer)` is present in both with exact definition hash `e8c57ae8502b2ac4aa56781a5376ce1c`; its schema USAGE and function EXECUTE are denied to anon/authenticated/service_role in both. The cron registration is maintained by the separate `supabase/focus-countdown-cron.sql` operational script.

## Routine and ACL interpretation

- The 22 application routine signatures are present in both main replay and hosted. Five `pg_get_functiondef` hashes differ only because the stored source formatting/whitespace differs; direct body review of `cleanup_push_history`, `edit_schedule`, `handle_new_user`, `limit_push_devices`, and `schedule_revision` found equivalent executable logic.
- The main-only replay's `limit_push_devices()` ACL is broader than hosted because vanilla migration replay inherits default privileges. Full candidate migration `20261219000000_restrict_push_device_trigger_execution.sql` corrects the state; candidate artifact confirms `anon=false`, `authenticated=false`, `service_role=true`, matching hosted. This is a tested forward reconstruction, not recovery of original SQL provenance for hosted row `20261023213717`.
- F2 migration `20261101000000_calendar_batch_hardening.sql` intentionally revokes the legacy `edit_schedule` RPC. The migration documents current web writes via `mutate_schedule` and mobile writes using an `updated_at` optimistic predicate; repository code search found no active application RPC call to `edit_schedule`. Keep this as an intentional F2 behavior change and verify client compatibility before release.
- `integration_api` remains SECURITY DEFINER and executable by anon by design for its bearer-token integration endpoint; its current body enforces token lookup and operation allow-listing. Keep the advisor warning documented for explicit security review.

## Extension and operational scheduler interpretation

Hosted extensions: `pg_stat_statements`, `pgcrypto`, `uuid-ossp`, `pg_graphql`, `pg_cron`, `pg_net`, `plpgsql`, and `supabase_vault`. The vanilla replay installs `pgcrypto` into `public`; hosted Supabase has it in `extensions`. The migrations use `CREATE EXTENSION IF NOT EXISTS`, so they do not relocate the already-installed hosted extension.

The two scheduler effects have committed operational SQL outside the numbered migration directory:
- `supabase/mobile-push-cron.sql` configures pg_cron/pg_net and the `focus-mobile-reminders` job.
- `supabase/focus-countdown-cron.sql` configures `focus-expired-countdowns`.

Both jobs were previously observed active with 1,440 successful SQL scheduler invocations and zero failures in the preceding 24-hour window. This is scheduler invocation evidence, not proof that the downstream HTTP dispatch or push provider delivered each notification.

## Hosted migration registry mapping

- `20261024042728_widen_mobile_reminder_catchup_window` and `20261024042740_align_mobile_push_delivery_catchup` map many-to-one to `20261024010000_push_catchup_window.sql`. The hosted and local function hashes match exactly: `claim_push_reminders` = `42bcb7a662e1ac672fcde2db84a5a1d4`; `check_push_delivery` = `e54cb480278ef9af3351d16308eca0eb`. Current effects are confirmed; the original two separate historical SQL files/registry insertion provenance are not reconstructed byte-for-byte.
- `20261023214723_enable_mobile_push_scheduler_extensions` and `20261026000726_enable_focus_expired_countdown_cron` map to the two operational SQL scripts above, not missing numbered migrations.
- `20261023213717_restrict_push_device_trigger_execution` has a verified current ACL effect and a new tested forward migration, but the original historical SQL source remains unrecovered.
- The remaining 14 registry rows have confirmed effect mappings to the corresponding local main SQL files based on exact category fingerprints, function hashes/ACLs, and the object inventory. Historical registry timestamps still differ from local filename prefixes; do not treat semantic/effect mapping as byte-identical provenance.

## Remaining release gates

1. Keep the exact historical source gap for `20261023213717` documented; do not invent provenance.
2. Review the two-to-one catch-up history as a many-to-one final-state mapping.
3. Complete a disposable hosted migration-reconciliation rehearsal; no production `db push` or `migration repair` is authorized by this evidence.
4. Complete hosted two-GoTrue-owner acceptance. The disposable CI fixture does not prove hosted GoTrue behavior.
5. Run a production-scale `EXPLAIN (ANALYZE, BUFFERS)` review for the new confirmed-receipt GIN lookup before enabling Smart Calendar.
6. Verify all supported web/mobile clients against the intentional `edit_schedule` RPC revocation.

No production DDL, registry repair, migration push, cron change, feature-flag change, or deployment was performed.