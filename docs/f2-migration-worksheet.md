# Offline migration reconciliation worksheet — updated 2026-12-20

Current inspected refs:
- Main: `34b8ca8a159e730a678fdb443eda7962e9aac3ed` (25 SQL migration files).
- Candidate PR #112: `c277d80c18388cebdec1a13c2dbffc0649c01946` (42 SQL migration files).
- Connected hosted Focus project: 17 applied migration registry rows (fresh read-only inventory).
- Candidate adds 17 SQL files over main; this is not the same as saying 17 hosted rows are missing or that all 17 have been applied.

This worksheet is a reconciliation record, **not** a migration repair plan. The hosted registry identifiers differ from committed filenames. The detailed mapping below classifies exact-name/version matches, probable aliases, operational scripts, semantic effect evidence and unresolved historical provenance separately. No mapping based only on a similar filename is treated as byte-identical SQL provenance.

Fresh read-only inspection on 2026-12-20 confirms the 17 hosted version/name pairs listed in the reconciliation table. Existing catalog evidence supports several semantic effect mappings, but the full current Main/Candidate/Hosted object-effect matrix still requires the isolated hosted rehearsal and independent review. The hosted registry is not being modified.

| Local file | Scope | SHA-256 | Candidate hosted version/name from #55 |
|---|---|---|---|
| [001_create_focus_sessions.sql](../supabase/migrations/001_create_focus_sessions.sql) | main | `156af652e501614c31fc5a190f2fbfdd6ea20b1759ffb5f351fdbca3b95e8866` | Unknown — requires complete remote inventory |
| [002_create_skills.sql](../supabase/migrations/002_create_skills.sql) | main | `e9afc11f6156b96d31a715af612d3b0b79002922391c40fe832db593ceceebb4` | Unknown — requires complete remote inventory |
| [003_focus_sessions_rls.sql](../supabase/migrations/003_focus_sessions_rls.sql) | main | `5a7fc797911a13c4ed3bb24ec24d028f53fec38db40a437f98030c1120751624` | Unknown — requires complete remote inventory |
| [004_skills_rls.sql](../supabase/migrations/004_skills_rls.sql) | main | `67dedf8e4a530fea21d39a5889790f4801bb92efddc6b244a01b069e450da7cd` | Unknown — requires complete remote inventory |
| [005_active_session_unique.sql](../supabase/migrations/005_active_session_unique.sql) | main | `d8c4af96efe8d5c42c301b44778112e95fa04764d1d77073b4ff10ee4688de97` | Unknown — requires complete remote inventory |
| [006_add_skill_id_to_focus_sessions.sql](../supabase/migrations/006_add_skill_id_to_focus_sessions.sql) | main | `963da3699ffb788b936470360633eb181cb828676b7f5b1c3c64f1a32e8ed37e` | Unknown — requires complete remote inventory |
| [007_create_profiles.sql](../supabase/migrations/007_create_profiles.sql) | main | `fd9104c46ec24528c62dae5b1e7e65d6792694a73ba8acc303c072356618a506` | Unknown — requires complete remote inventory |
| [008_create_schedules.sql](../supabase/migrations/008_create_schedules.sql) | main | `7d59b896cc183bf915e3d709c039a9a3ceb0947f24044c6b6a4622c84fe65c48` | Unknown — requires complete remote inventory |
| [009_planning_workflow.sql](../supabase/migrations/009_planning_workflow.sql) | main | `a96ee5b70f1e97620f2d385a4d32183a80093863485cf425c77ab41c94b03d84` | Unknown — requires complete remote inventory |
| [20260930002658_enforce_session_skill_ownership.sql](../supabase/migrations/20260930002658_enforce_session_skill_ownership.sql) | main | `1a5ef24bbc93c345b2cacd1e4daa99490a9059152f4dfdc876e37abf0e901701` | Unknown — requires complete remote inventory |
| [20261022000000_restore_session_schedule_ownership.sql](../supabase/migrations/20261022000000_restore_session_schedule_ownership.sql) | main | `af93bb174b200316cc25f3f52eba1639c0bf68f361824dbf05d42ab7a329c541` | Unknown — requires complete remote inventory |
| [20261023000000_ai_integrations.sql](../supabase/migrations/20261023000000_ai_integrations.sql) | main | `b2906ffcd4f10ed9b7949efb194634fe9615f602cff06436390f3de757d097f1` | Unknown — requires complete remote inventory |
| [20261023010000_mobile_push.sql](../supabase/migrations/20261023010000_mobile_push.sql) | main | `fabccfb6b7b8e1a16f01c89e01300bb9b29269671eaccc3b75a9c21b6ee4d798` | Unknown — requires complete remote inventory |
| [20261024010000_push_catchup_window.sql](../supabase/migrations/20261024010000_push_catchup_window.sql) | main | `36aadb9a3a904b4f7bb2956c516a60d5c61f725c86316f9eea5e2d5d0f885032` | Unknown — requires complete remote inventory |
| [20261024020000_push_policy_and_index.sql](../supabase/migrations/20261024020000_push_policy_and_index.sql) | main | `13a454e347926a1e75031815b5d27a242982fb9b9c0e3c6ef5603e4dec94195c` | Unknown — requires complete remote inventory |
| [20261024030000_lock_down_auth_trigger.sql](../supabase/migrations/20261024030000_lock_down_auth_trigger.sql) | main | `9094e1ab58b234a411a804eb2e1b50dc00953f8f70ca3d36fde2d25a42d5e341` | Unknown — requires complete remote inventory |
| [20261025000000_focus_state.sql](../supabase/migrations/20261025000000_focus_state.sql) | main | `d484f3bf705390f5d42424df3bb952ade7671fafee62df632d70b579640f04b3` | 20261025044752 / focus_v1_20261025000000_state |
| [20261025010000_focus_cycles.sql](../supabase/migrations/20261025010000_focus_cycles.sql) | main | `a36b10a781352d2b771a933c382e44f54b81716bea87473f9dbd493470d9285b` | 20261025044805 / focus_v1_20261025010000_cycles |
| [20261025020000_time_blocks.sql](../supabase/migrations/20261025020000_time_blocks.sql) | main | `262a5151af0ce08c7c33ffc7e40356212ebc898e05bbaf5a17b4a05cde040273` | 20261025044816 / focus_v1_20261025020000_time_blocks |
| [20261025030000_planned_actual.sql](../supabase/migrations/20261025030000_planned_actual.sql) | main | `e48d8595eae5147274cb1ecf82c7c2d70d9e85687f857b17cee48842c12fce9c` | 20261025044829 / focus_v1_20261025030000_planned_actual |
| [20261025040000_remove_duplicate_schedule_index.sql](../supabase/migrations/20261025040000_remove_duplicate_schedule_index.sql) | main | `3574ad50f67a2c55b223cfc01068407415542a266008997bea2105c5f00cdcd3` | 20261025045528 / focus_v1_20261025040000_remove_duplicate_schedule_index |
| [20261025050000_cache_auth_identity_in_owner_rls.sql](../supabase/migrations/20261025050000_cache_auth_identity_in_owner_rls.sql) | main | `10d2c177ca04c7e2f29d95c169917a4a2e16a30d6f8cbdd3f8b470277825777c` | 20261025114225 / focus_v1_20261025050000_cache_auth_identity_rls |
| [20261025060000_validate_ai_schedule_wall_times.sql](../supabase/migrations/20261025060000_validate_ai_schedule_wall_times.sql) | main | `0ad56ae4123e8bbd01a72c48b5d4547debea86543c210e203d5c5ca23198fcbf` | Unknown — requires complete remote inventory |
| [20261025070000_background_focus_completion.sql](../supabase/migrations/20261025070000_background_focus_completion.sql) | main | `dcd1a0bf992037587408989ea92f37aebb0318f37367c7defd065a5e08b2f223` | Unknown — requires complete remote inventory |
| [20261025080000_ai_deadlines_and_skills.sql](../supabase/migrations/20261025080000_ai_deadlines_and_skills.sql) | main | `bf0debea24ef95db94d7bef329ac739eca8d304c32d0fb57f2d20baa5cd60701` | Unknown — requires complete remote inventory |
| [20261101000000_calendar_batch_hardening.sql](../supabase/migrations/20261101000000_calendar_batch_hardening.sql) | integration only | `48b37ba05be3b7492d2b490df230e511e4a56c6153cc75c693b0db7c336f1954` | Unknown — requires complete remote inventory |
| [20261103000000_calendar_plan_ledger.sql](../supabase/migrations/20261103000000_calendar_plan_ledger.sql) | integration only | `48ffeefec750a0d68c43c66426eb3669ccbd7ca1305a67b6b3f1e645bfc5340d` | Unknown — requires complete remote inventory |
| [20261103010000_calendar_plan_confirm.sql](../supabase/migrations/20261103010000_calendar_plan_confirm.sql) | integration only | `f9f67ee19131739cc3158c8f049e50545b73dbefb67cee919d8535440ce95a4a` | Unknown — requires complete remote inventory |
| [20261103020000_calendar_plan_undo.sql](../supabase/migrations/20261103020000_calendar_plan_undo.sql) | integration only | `c70f0a86d23918b4d5dcce360cb6cfb830f2abb4d7ade06285b3cb678131b13a` | Unknown — requires complete remote inventory |
| [20261103030000_calendar_write_gate.sql](../supabase/migrations/20261103030000_calendar_write_gate.sql) | integration only | `fe8797811cc72898171b8d3f8e17bc72cd2aea25a5b5fbb6f6326cce6f11744a` | Unknown — requires complete remote inventory |
| [20261103040000_calendar_undo_counter.sql](../supabase/migrations/20261103040000_calendar_undo_counter.sql) | integration only | `852cd0e664034036f9aeb1408ff41d9772519415ffd356d5c6d037187b461a90` | Unknown — requires complete remote inventory |
| [20261104000000_calendar_preview_snapshot.sql](../supabase/migrations/20261104000000_calendar_preview_snapshot.sql) | integration only | `0bdb222313bcab8f8df0ea3bef8ad07d38404462a7e63fe29a4d23ab755bc3f9` | Unknown — requires complete remote inventory |
| [20261104010000_calendar_lock_controls.sql](../supabase/migrations/20261104010000_calendar_lock_controls.sql) | integration only | `432ecc6f12272d435b4862b3714ec23c0218f4af796522c0a51adda2f97322f3` | Unknown — requires complete remote inventory |

Before any repair: obtain the intended project’s complete sanitized registry and schema-only snapshot, verify each SQL effect and permission independently, resolve all remote-only rows, then rehearse an explicitly reviewed mapping in a disposable linked instance. Do not rerun SQL merely to fix version bookkeeping. No repair commands or production changes are authorized by this worksheet.

The six public examples were supplied to the existing offline preflight as `complete:false`; it must reject that input as `INCOMPLETE_INVENTORY`. This expected rejection is evidence that incomplete metadata cannot clear the release gate, not evidence that the production schema is missing these migrations.


## Fresh complete hosted reconciliation evidence — 2026-12-19

This section supersedes the earlier worksheet statement that no live metadata was available. A fresh `mcp__Supabase.list_migrations` read of the intended project returned 17 rows. The listing is complete as returned by the connected Supabase tool; no production writes or registry repairs were performed. Candidate commit inspected: `2b413a739998e048066a2c64763dc207ae687ffb` (39 local SQL files; 14 added relative to main).

### All 17 remote registry rows

| Hosted version | Hosted name | Candidate local relationship | Live evidence / disposition |
|---|---|---|---|
| `20260930003353` | `enforce_session_skill_ownership` | probable alias of `20260930002658_enforce_session_skill_ownership.sql` | Owner policy effects exist; local/remote version mismatch remains. |
| `20261023213717` | `restrict_push_device_trigger_execution` | no same-purpose standalone migration file | `limit_push_devices` is SECURITY DEFINER and executable only by postgres/service_role; effect present, source migration absent locally. |
| `20261023214723` | `enable_mobile_push_scheduler_extensions` | no same-purpose standalone migration file | `pg_cron` 1.6.4 and `pg_net` 0.19.5 installed; mobile dispatch cron job exists. |
| `20261024042728` | `widen_mobile_reminder_catchup_window` | confirmed effect mapping to `20261024010000_push_catchup_window.sql` | `claim_push_reminders(timestamptz,integer)` definition hash exactly matches the hosted function (`42bcb7a662e1ac672fcde2db84a5a1d4`). |
| `20261024042740` | `align_mobile_push_delivery_catchup` | confirmed effect mapping to `20261024010000_push_catchup_window.sql` | `check_push_delivery(uuid,uuid,timestamptz)` definition hash exactly matches the hosted function (`e54cb480278ef9af3351d16308eca0eb`). |
| `20261024050644` | `optimize_push_delivery_index_and_device_rls` | probable alias of `20261024020000_push_policy_and_index.sql` | `push_deliveries_schedule_idx` exists; push-device owner policy/indexes exist. |
| `20261024052120` | `revoke_public_auth_trigger_execution` | probable alias of `20261024030000_lock_down_auth_trigger.sql` | `handle_new_user` EXECUTE ACL is postgres/service_role only. |
| `20261025044752` | `focus_v1_20261025000000_state` | alias of `20261025000000_focus_state.sql` | Focus state columns and guard routine/trigger exist. |
| `20261025044805` | `focus_v1_20261025010000_cycles` | alias of `20261025010000_focus_cycles.sql` | Cycle and break columns exist. |
| `20261025044816` | `focus_v1_20261025020000_time_blocks` | alias of `20261025020000_time_blocks.sql` | `deadline`, `deferral_count`, `mutate_schedule` and DST guard exist. |
| `20261025044829` | `focus_v1_20261025030000_planned_actual` | alias of `20261025030000_planned_actual.sql` | `focus_segments` table, RLS policy, indexes and interval recorder exist. |
| `20261025045528` | `focus_v1_20261025040000_remove_duplicate_schedule_index` | alias of `20261025040000_remove_duplicate_schedule_index.sql` | Redundant index is absent; original schedule owner/date index remains. |
| `20261025114225` | `focus_v1_20261025050000_cache_auth_identity_rls` | alias of `20261025050000_cache_auth_identity_in_owner_rls.sql` | Owner policies exist with cached auth identity; policy semantics still require full comparison. |
| `20261025144255` | `focus_v1_20261025060000_validate_ai_schedule_wall_times` | alias of `20261025060000_validate_ai_schedule_wall_times.sql` | `integration_api` contains profile-timezone wall-time validation and deadline/skill operations. |
| `20261026000707` | `focus_v1_20261025070000_background_focus_completion` | alias of `20261025070000_background_focus_completion.sql` | `focus_internal.complete_expired_countdowns` exists; countdown cron job exists. |
| `20261026000726` | `enable_focus_expired_countdown_cron` | no matching local migration file | `focus-expired-countdowns` cron job is installed and invokes the internal completion routine. |
| `20261026002137` | `focus_v1_20261025080000_ai_deadlines_and_skills` | alias of `20261025080000_ai_deadlines_and_skills.sql` | `integration_api` supports `list_skills` and `deadline` fields; live function body matches candidate behavior. |

The table distinguishes a probable semantic alias from proof of identical SQL bytes. In particular, the two catch-up registry rows do not have a defensible one-to-one mapping to the single committed catch-up file, and three hosted records have no corresponding standalone local migration file. These are still reconciliation findings, not permission to rewrite the registry.

### Local files whose effects are present but whose registry provenance is unresolved

The following committed files have relevant live objects, but no corresponding exact hosted version row can be assigned from the registry alone: `001`–`009` legacy foundation files; `20261022000000_restore_session_schedule_ownership.sql`; `20261023000000_ai_integrations.sql`; and `20261023010000_mobile_push.sql`. The live schema contains the foundational relations, owner policies, `integration_tokens` / `integration_activity` / `integration_api`, and push tables/functions. This confirms substantial SQL effects are present, but does not prove each original file was applied byte-for-byte or in filename order. Preserve them as unresolved historical/manual application candidates until a full definition comparison is recorded.

### Seventeen candidate-only migrations not deployed to this hosted project

None of the following 17 version identifiers appears in the complete 17-row hosted registry. The first 14 feature migrations have their expected objects/columns absent. The 20261219000000 forward ACL migration is a special catch-up case: its target ACL effect is already observed on production, but the new version is not in the registry and the original historical SQL provenance remains unresolved. The final two calendar migrations have their expected candidate objects/columns absent:

- `20261101000000_calendar_batch_hardening.sql`
- `20261103000000_calendar_plan_ledger.sql`
- `20261103010000_calendar_plan_confirm.sql`
- `20261103020000_calendar_plan_undo.sql`
- `20261103030000_calendar_write_gate.sql`
- `20261103040000_calendar_undo_counter.sql`
- `20261104000000_calendar_preview_snapshot.sql`
- `20261104010000_calendar_lock_controls.sql`
- `20261106000000_execution_recovery.sql`
- `20261106010000_calendar_work_preferences.sql`
- `20261106020000_account_export.sql`
- `20261106030000_account_export_order.sql`
- `20261114000000_monotonic_schedule_revision.sql`
- `20261126000000_privacy_access_controls.sql`
- `20261219000000_restrict_push_device_trigger_execution.sql` — a new forward migration that reproduces the already-observed current trigger ACL state; the original hosted registry row remains historical provenance, not this file.
- `20261219010000_calendar_receipt_provenance_lookup.sql`
- `20261219020000_calendar_owner_lock_order.sql`

Specific negative evidence: `apply_schedule_batch`, calendar draft/confirm/undo/snapshot/lock RPCs, `calendar_plan_state`, `calendar_plan_drafts`, `calendar_plan_receipts`, `calendar_task_locks`, `calendar_work_preferences`, `save_task_recovery`, `task_recovery_snapshot`, `account_export_page` and `revoke_account_connections` are absent. `schedules.remaining_minutes` and `schedules.resume_note` are absent. The live `schedule_revision` trigger function still has the old timestamp-only body and is not monotonic. Thus the hosted database has not received Smart Calendar batch/ledger/undo, execution recovery, persisted work hours, account export, monotonic revision or privacy access-control migrations.

### Schema inventory observed

Catalog counts: 11 public relations, 117 columns, 75 constraints, 29 indexes, 20 RLS policies, 21 public routines and 6 non-internal triggers. Installed extensions include `pg_cron` 1.6.4 and `pg_net` 0.19.5. Two cron jobs are present: mobile reminder dispatch and expired focus countdown completion. These are metadata-only observations; no user rows were read.

### Safe next action

Do not run `supabase db push` or `migration repair`. First produce a disposable replay of the pinned 25-file main baseline plus the candidate additions, compare schema definitions (including auth triggers, functions, RLS policies, grants, indexes, extensions and cron jobs), and separately identify the exact SQL source for the three remote-only records and the two-row/one-file catch-up history. Then build a reviewed, complete 39-file/17-row reconciliation plan and rehearse it against a throwaway project. Production registry edits or DDL remain outside this work and require a separately reviewed authorization.
## Fresh read-only routine ACL and scheduler evidence — 2026-12-19 07:00 UTC

In addition to the 17-row registry and catalog inventory above, read-only `pg_get_functiondef`, routine ACL and `cron.job` queries were run against the intended hosted project. No application rows, secrets or token values were selected.

| Live object | Observed hosted state | Local source relationship | Reconciliation assessment |
|---|---|---|---|
| `public.limit_push_devices()` | SECURITY DEFINER; owner postgres; EXECUTE ACL only postgres and service_role | Function and trigger are defined in `20261023010000_mobile_push.sql` | Function body is represented locally; hosted ACL hardening is an additional historical effect. The separately registered `20261023213717_restrict_push_device_trigger_execution` has no standalone local file. |
| `public.claim_push_reminders(timestamptz,integer)` | Current body uses catch-up eligibility through the planned start, with bounded retries and lease semantics | Final body corresponds to the version in `20261024010000_push_catchup_window.sql`; the earlier `20261023010000_mobile_push.sql` body differs | Supports the semantic relationship of `20261024042728_widen_mobile_reminder_catchup_window`; exact original SQL/version provenance remains unproven. |
| `public.check_push_delivery(uuid,uuid,timestamptz)` | Current body rechecks ownership, lease, schedule state, timezone and lead-time eligibility | Final body corresponds to `20261024010000_push_catchup_window.sql`; the earlier mobile-push definition differs | Supports the semantic relationship of `20261024042740_align_mobile_push_delivery_catchup`; two hosted revisions are collapsed into one local final-state migration. Do not claim byte-identical or one-to-one provenance. |
| `public.handle_new_user()` | SECURITY DEFINER; owner postgres; EXECUTE ACL only postgres and service_role | `20261024030000_lock_down_auth_trigger.sql` revokes client/public EXECUTE | Live ACL is consistent with intended hardening effect. |
| `public.integration_api(text,text,jsonb)` | SECURITY DEFINER; owner postgres; EXECUTE ACL postgres, anon, service_role (not authenticated) | `20261025080000_ai_deadlines_and_skills.sql` grants anon and revokes public/authenticated | The anon grant is an intentional bearer-token API design: function validates an `ft_` token by SHA-256 hash, checks revocation/expiry, applies a per-token request limit, scopes every operation to token owner and gates writes on token scope. Supabase lint 0028 therefore remains a documented intentional exposure, not a blanket false positive; it still requires ongoing code review and rate-limit/abuse monitoring. Never expose token material in logs or responses. |
| `focus_internal.complete_expired_countdowns(integer)` | SECURITY INVOKER, owner postgres, ACL postgres only; rejects callers unless `current_user='postgres'` | Function is in `20261025070000_background_focus_completion.sql` | Function effect is represented locally. |
| Cron `focus-expired-countdowns` | Active, every minute, invokes `focus_internal.complete_expired_countdowns()` | No local migration creates this cron job | Corresponds semantically to hosted registry row `20261026000726_enable_focus_expired_countdown_cron`; local source migration is absent. |
| Cron `focus-mobile-reminders` | Active, every minute, posts to the app dispatch endpoint using Vault-backed values | Job setup is not represented in the inspected local mobile-push migration files | Scheduler configuration remains an additional hosted effect requiring source/provenance recovery. Secret values were not queried. |

### Revised classification

- **Push reminder catch-up:** the two hosted registry records represent two successive routine revisions whose final bodies are included together in one local migration. Keep the version-to-file relationship many-to-one and explicitly unverified at the byte level.
- **Remote-only hardening/scheduler records:** `restrict_push_device_trigger_execution` and `enable_focus_expired_countdown_cron` have live effects but no corresponding standalone local SQL migration. The active mobile-reminder cron job is another live scheduler object whose exact creation source is not represented in the inspected local files.
- **Intentional public API:** `integration_api` being executable by `anon` is expected for the bearer-token integration endpoint, but the SECURITY DEFINER boundary must remain narrow. The live body currently uses owner-scoped token lookup and strict operation allow-listing. Keep the advisor warning documented until a security reviewer explicitly accepts this design or the API is moved behind an authenticated server boundary.
- **No registry or schema changes:** these observations are evidence only. Do not synthesize historical SQL or edit hosted migration versions from observed effects. Recovery still requires source provenance, disposable replay, definition/ACL/trigger/cron comparison and separately reviewed authorization.



## Fresh complete hosted registry snapshot — 2026-12-19 07:10 UTC

A second read-only query against `supabase_migrations.schema_migrations` returned all 17 hosted rows (version and name only). This supersedes the earlier statement that the other 11 remote rows were unknown. It does **not** prove SQL equivalence; object-definition evidence is tracked separately above.

| Hosted version | Hosted name | Local source candidate | Evidence grade |
|---|---|---|---|
| `20260930003353` | `enforce_session_skill_ownership` | `20260930002658_enforce_session_skill_ownership.sql` | **Confirmed semantic alias** by name and previously documented history; exact SQL hash comparison still required. |
| `20261023213717` | `restrict_push_device_trigger_execution` | No standalone local file; related function/trigger is defined in `20261023010000_mobile_push.sql` | **Remote-only registry row**; live ACL was inspected and matches the intended restriction, but original migration SQL/source is missing. |
| `20261023214723` | `enable_mobile_push_scheduler_extensions` | No standalone local file identified | **Remote-only registry row**; hosted pg_cron/pg_net extensions are installed, but extension creation provenance and exact SQL remain missing. |
| `20261024042728` | `widen_mobile_reminder_catchup_window` | `20261024010000_push_catchup_window.sql` | **Semantic candidate**; hosted claim function body matches the final catch-up behavior, not a byte-identical one-to-one source mapping. |
| `20261024042740` | `align_mobile_push_delivery_catchup` | `20261024010000_push_catchup_window.sql` | **Semantic candidate**; hosted delivery-check body matches the final catch-up behavior. Two hosted revisions are represented by one local final-state migration. |
| `20261024050644` | `optimize_push_delivery_index_and_device_rls` | `20261024020000_push_policy_and_index.sql` | **Semantic candidate** based on matching index/RLS effects; exact hosted SQL and complete object diff still required. |
| `20261024052120` | `revoke_public_auth_trigger_execution` | `20261024030000_lock_down_auth_trigger.sql` | **Strong semantic match**; hosted trigger function ACL is restricted to postgres/service_role. |
| `20261025044752` | `focus_v1_20261025000000_state` | `20261025000000_focus_state.sql` | **Documented alias** in Issue #55; still requires definition-level replay comparison. |
| `20261025044805` | `focus_v1_20261025010000_cycles` | `20261025010000_focus_cycles.sql` | **Documented alias** in Issue #55; still requires definition-level replay comparison. |
| `20261025044816` | `focus_v1_20261025020000_time_blocks` | `20261025020000_time_blocks.sql` | **Documented alias** in Issue #55; still requires definition-level replay comparison. |
| `20261025044829` | `focus_v1_20261025030000_planned_actual` | `20261025030000_planned_actual.sql` | **Documented alias** in Issue #55; still requires definition-level replay comparison. |
| `20261025045528` | `focus_v1_20261025040000_remove_duplicate_schedule_index` | `20261025040000_remove_duplicate_schedule_index.sql` | **Documented alias** in Issue #55; still requires definition-level replay comparison. |
| `20261025114225` | `focus_v1_20261025050000_cache_auth_identity_rls` | `20261025050000_cache_auth_identity_in_owner_rls.sql` | **Documented alias** in Issue #55; filename suffix differs from hosted name, verify exact SQL effect. |
| `20261025144255` | `focus_v1_20261025060000_validate_ai_schedule_wall_times` | `20261025060000_validate_ai_schedule_wall_times.sql` | **Documented alias** in prior worksheet; exact SQL hash and function/trigger effects still required. |
| `20261026000707` | `focus_v1_20261025070000_background_focus_completion` | `20261025070000_background_focus_completion.sql` | **Documented alias** in prior worksheet; live function body and ACL were independently inspected. |
| `20261026000726` | `enable_focus_expired_countdown_cron` | No standalone local file identified | **Remote-only registry row**; active cron job and target function were independently inspected, but creation SQL/source is missing. |
| `20261026002137` | `focus_v1_20261025080000_ai_deadlines_and_skills` | `20261025080000_ai_deadlines_and_skills.sql` | **Documented alias** in prior worksheet; live integration_api definition and ACL were independently inspected. |

### What this inventory does and does not establish

- The hosted registry is exactly **17 rows** at this read time. The local directory is **39 SQL files** plus README. The raw count difference is not itself a defect: initial schema files, hand-applied migrations, aliases and missing historical source all need separate treatment.
- The two scheduler/extension rows have operational SQL sources outside `supabase/migrations/` (see the source-location correction below). The historical trigger-ACL row still lacks recovered original migration SQL; the new forward migration reproduces current state but is not historical provenance.
- Catch-up history is many-to-one: two hosted versions correspond to one local final-state migration. Do not mark either hosted version as a duplicate of the other or use filename equality as proof.
- The Focus V1 hosted aliases listed in the worksheet are present in the fresh 17-row inventory. Treat each mapping as semantic until exact historical SQL and object effects are reconciled; the clean candidate replay does not itself prove production registry parity.
- This inventory is not a migration repair script. Do not use `migration repair`, edit the production registry, run `db push`, or apply candidate SQL to production on the strength of this table.
- The candidate branch is now 188 commits ahead of main. PR #99 is a large integration candidate, not a small isolated migration-only change. Any future integration must preserve the exact tested SHA and remain behind the existing release gates.

## Exact latest candidate checks — 2026-12-19 07:06 UTC

Candidate `553cf811e67f8a50172a59ce6c5175e45d5f5bdf` completed workflow run [50457945350](https://github.com/Geochelone666/focus-tracker-saas/actions/runs/50457945350). Exact-SHA checks: `ci`, `mobile`, `postgres-calendar`, `e2e`, and Vercel Preview Comments all concluded `success`. This validates CI and the current Preview feedback check only; it does not satisfy the independent Issue #74 contract review, hosted two-GoTrue-user acceptance, migration provenance/replay, or production release authorization.


## Source-location correction and scheduler health — 2026-12-19 07:15 UTC

The earlier table's wording "no standalone local file identified" meant "not under `supabase/migrations/`"; it must **not** be read as "no source exists in the repository". A repository-wide source search located both optional hosted scheduler scripts outside the migrations directory:

| Hosted effect | Exact committed source | Status |
|---|---|---|
| `pg_cron` + `pg_net` extension setup and `focus-mobile-reminders` registration | `supabase/mobile-push-cron.sql` | Source recovered. The script validates presence of Vault secret names, re-schedules the named job and posts to the app dispatch route. It deliberately lives outside `migrations/`. |
| `focus-expired-countdowns` registration | `supabase/focus-countdown-cron.sql` | Source recovered. It registers the one-minute call to the private countdown completion function; deliberately separate from the function migration. |

Consequently, the two scheduler rows and the extension row are **not missing-source defects**. They are intentionally deployed operational SQL outside the numbered migration directory. Their registry IDs should not be mapped to a nonexistent numbered migration. The trigger ACL restriction row still has no standalone source file under migrations; its exact SQL may be recoverable from prior deployment history, but the live ACL effect is independently observed.

### Live scheduler health (read-only aggregate query)

Both production jobs were active at the inspection time, scheduled every minute. For the preceding 24 hours, each reported **1,440 successful pg_cron invocations and zero failed invocations**; the latest successful invocation for each was at `2026-12-19 07:14:00 UTC`. Installed extension versions were `pg_cron 1.6.4` in `pg_catalog` and `pg_net 0.19.5` in `public`.

This proves scheduler SQL invocations succeeded, not that the mobile HTTP dispatcher returned HTTP 200 or that a push provider accepted/delivered a notification. The runbook `docs/push-operations.md` explicitly distinguishes those layers. No request headers, Vault values, response bodies or user/device data were queried.

### Updated reconciliation interpretation

- Registry row `20261023214723_enable_mobile_push_scheduler_extensions` corresponds to the operational setup represented by `supabase/mobile-push-cron.sql`, not a numbered migration.
- Registry row `20261026000726_enable_focus_expired_countdown_cron` corresponds to `supabase/focus-countdown-cron.sql`, not a numbered migration.
- The current operational scripts are present in main and unchanged in the candidate baseline. Their runtime health is verified; their exact historical registry insertion provenance is not byte-for-byte reconstructed.
- No SQL, cron schedule, extension, Vault secret, production schema or migration registry was changed.


## Forward hardening for device-limit trigger ACL — 2026-12-19

Repository history/branch inspection did not recover the exact original SQL for hosted registry row `20261023213717_restrict_push_device_trigger_execution`. The candidate now adds a new, idempotent forward migration `20261219000000_restrict_push_device_trigger_execution.sql` to reproduce the **observed current ACL state** on a clean replay: revoke direct EXECUTE from PUBLIC/anon/authenticated; retain postgres/service_role; leave the trigger installed. A dedicated SQL regression checks both browser-role denial and trigger existence. This is deliberately a new forward migration and is not represented as byte-identical provenance for the historical hosted row. The original row remains separately classified as historical source not recovered.

This migration must pass the exact candidate PostgreSQL 17 replay before it is treated as tested. No production SQL was executed.


## Latest exact-SHA verification — 2026-12-19 07:53 UTC

- Candidate: `release/f2-candidate@34b60424f467d834bff4ec2cdaf70f8cd902b73e`; PR #99 is 188 commits ahead of main and 0 behind.
- The candidate tree contains **40 local SQL migration files**, counted directly from the GitHub directory listing; 15 are additive relative to the 25-file main baseline.
- Exact-SHA GitHub Actions run [50461916604](https://github.com/Geochelone666/focus-tracker-saas/actions/runs/50461916604) completed successfully: `ci`, `mobile`, `postgres-calendar`, and Chromium `e2e` all PASS.
- The PostgreSQL job replayed the candidate migrations on disposable PostgreSQL 17 and passed the real two-connection concurrency/rollback suite. The new push-device ACL/10-device-cap SQL test is explicitly invoked and logged as PASS.
- GitHub commit status is green. Vercel reports the Preview deployment completed; the Vercel Preview Comments check reports no unresolved feedback. Smart Calendar remains default-off and is not enabled against the production-linked Supabase project.
- The connected Focus Supabase project is ACTIVE_HEALTHY on PostgreSQL 17.6.1 with 17 hosted migration registry rows. No development branch exists. The current branch quote is USD $0.01344/hour; no branch was created because this nonzero recurring charge requires explicit approval.
- **Still blocked:** historical mapping and object-effect reconciliation between 17 hosted registry rows and 40 local files; a disposable hosted reconciliation rehearsal; and real hosted two-GoTrue-owner acceptance. The green CI replay uses fixture identities and does not prove hosted registry parity or hosted GoTrue behavior.
- No production `db push`, migration repair, registry edit, SQL DDL, data mutation, feature-flag change, or deployment was performed.


## Latest reproducible schema comparison

The sanitized Main/Candidate/Hosted catalog fingerprint report and reproducible exporter are being re-integrated against the current candidate through a follow-up stacked integration branch. The original PR #108 remains Draft on its older base; do not merge it directly. Its evidence run established main-vs-hosted effect matches for columns, constraints, indexes, RLS policies, ACLs and triggers, with documented platform and historical-provenance exceptions. The consolidated catch-up mappings above are supported by exact hosted function-definition hashes; original separate historical SQL provenance remains unreconstructed.


## Current production volume and candidate receipt query evidence — 2026-12-20

A read-only query against the connected hosted Focus project returned exact current counts:
- `public.schedules`: **3 rows**.
- `public.focus_sessions`: **61 rows**.
- Candidate-only `public.calendar_plan_receipts` and `public.calendar_plan_state`: **not present** on hosted production, as expected before candidate migration rollout.

The hosted dataset is currently too small to support a meaningful production-scale latency claim for the new receipt-ledger path. No candidate migration was applied to production.

The exact candidate PostgreSQL 17 CI replay used a synthetic workload with **201 task rows and 10,201 receipt rows**. Its `EXPLAIN ANALYZE` evidence showed:
- `calendar_plan_receipts_user_id_undo_request_id_key` used for the owner-scoped receipt lookup;
- the `receipt_items` CTE materialized/scanned once (`loops=1`);
- 201 grouped task results;
- approximately **14.6 ms** actual execution time in the disposable CI database.

This is useful synthetic plan evidence, not a hosted benchmark or a production-scale latency guarantee. The live project has no development branch. Supabase quoted branch compute at **USD $0.01344/hour**; no branch was created because explicit approval is required for the recurring charge.

Next performance gate: after approval for a disposable hosted branch, replay the candidate there, seed a controlled scale ladder (including 10k/100k receipt rows), capture `EXPLAIN (ANALYZE, BUFFERS, WAL, SETTINGS)` and latency percentiles, and compare index/heap behavior. Do not run synthetic write-load tests or candidate DDL against production.

No production DDL, data writes, migration registry edits, feature-flag changes, or deployments were performed for this inspection.


### Fresh read-only API exposure review — 2026-12-20

The connected hosted project's Supabase security linter reports the anonymous GraphQL table-exposure warning for six tables and the authenticated GraphQL exposure warning for ten. This is an exposure-surface warning, not evidence by itself that anonymous users can read another owner's rows.

Catalog inspection confirmed RLS is enabled on all reviewed owner-scoped tables. The anon role has SQL SELECT grants on daily_reflections, focus_sessions, profiles, projects, schedules and skills; their policies are owner/authenticated-scoped and require an authenticated owner identity. The anon role has no SELECT grant on focus_segments, integration_activity, integration_tokens or push_devices. The real-GoTrue CI test has now been extended to query all six SELECT-granted tables as an anonymous PostgREST client and require zero visible rows; it also checks that the three sensitive tables reject direct anonymous SELECT and that integration_api returns 401 for an invalid token. These new anonymous assertions are pending exact-head CI at the time this note was written.

Function ACL review:
- integration_api(text,text,jsonb) is SECURITY DEFINER with an empty search_path; EXECUTE is granted to anon and service_role, not PUBLIC or authenticated. This is intentional as the narrow integration-token entry point; its body hashes bearer tokens, enforces expiry/revocation/scope/rate limits, and derives the owner from the token row.
- limit_push_devices() is SECURITY DEFINER with an empty search_path; EXECUTE is limited to postgres and service_role, consistent with trigger-only use.

The linter also reports leaked-password protection disabled and pg_net installed in public. Those are separate Auth-hardening/extension-placement decisions and are not silently changed in this migration-reconciliation task. No production settings, grants, policies, functions, extensions or data were changed.
