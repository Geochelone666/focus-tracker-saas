# Experimental Smart Calendar: real preview and commit workflow

The `/calendar/smart-plan` route now reads real owner tasks and supports generating
suggestions, selecting/editing changes, confirming, refreshing and undoing. It is
separate from the labelled fixture demo. The entry and every Server Action require
`FOCUS_SMART_CALENDAR_ENABLED=true`; the default is disabled. Enable only in a
reviewed isolated environment after applying the integration migrations. No
production flag or hosted schema was changed by this work.

## Data and authority

- `calendar_preview_snapshot()` is a STABLE SECURITY INVOKER SQL function. One
  statement reads the owner-scoped task/lock/receipt/version state under RLS.
  It returns at most 501 open tasks; the adapter refuses more than 500 instead
  of silently ignoring obstacles. Reads of receipt history stop at 200 entries.
- Only unchanged task revisions backed by confirmed receipts count as accepted
  scheduler placements. The global latest-receipt UUID is a concurrency token,
  not the provenance ID for every accepted task. The snapshot returns each
  accepted task's own receipt ID and exact task revision, plus the bounded set
  of receipt IDs that currently own accepted placements. Undo marks its receipt
  undone and increments the monotonic bigint CAS revision; older unaffected
  accepted placements retain their own receipt provenance. Older history outside
  the bounded lookup, manually changed tasks and manually timed tasks are
  conservatively fixed.
- The user chooses 1–14 days and explicit daily work windows (including weekends).
  UTC instants use account IANA time, reject DST gaps and use the later fold.
  Untimed locked tasks are excluded; active focus refuses preview. The live
  snapshot supplies bounded owner-scoped completed-task focus aggregates to the
  deterministic history estimator; it does not transfer raw session notes.
  External calendar events are still not connected, so the current empty external
  busy-event list must not be interpreted as calendar availability.
- Selected changes retain original microsecond revisions. A new staging wrapper
  checks the preview timezone while holding the profile row lock. Confirm/undo
  still use the existing B03 atomic validators, receipt IDs and revision checks.
  Manually edited slots get the same validation as algorithm placements.
- Pending confirmation IDs are kept in component state and, when browser storage
  is available, owner-namespaced localStorage. Retry reuses the request UUID.
  Undo also reuses its request UUID. No auth tokens or task contents are stored.
  After refresh the database snapshot supplies the latest undoable receipt.

## Deployment and rollback

Apply `20261104000000_calendar_preview_snapshot.sql` then
`20261104010000_calendar_lock_controls.sql` after all existing F2-B02/B03
migrations, only after the Issue #55 migration-drift gate is cleared. The migration
adds two narrow functions and no tables, data rewrites or new client table grants.
Disable the feature flag to hide the route and reject its actions. To remove just
this migration in an isolated rehearsal:

```sql
drop function public.set_calendar_task_lock(uuid,timestamptz,timestamptz,boolean);
drop function public.stage_calendar_preview(jsonb,jsonb,bigint,text);
drop function public.calendar_preview_snapshot();
```

Remove these entrypoints before rehearsing the earlier ledger rollback. Saved
plans and receipts are retained when disabling the feature or dropping these
functions. Do not drop ledger tables as a production backout.

## Validation and remaining gates

Unit/action checks cover feature gating, authentication, owner isolation, read
bounds, invalid windows, DST gaps/folds, fixed/locked task preservation, exact
revision encoding and retry IDs. The migrated algorithm-to-RPC regression now
uses the real snapshot and staging wrapper, checks accepted-plan preservation,
timezone mismatch, other-owner isolation and replay/undo. SQL snapshot policy
checks also run in the PostgreSQL 17 two-connection test job.

The Chromium fixture drives the real Next actions and migrated database through
390px generate → selective accept → manual 14:00/90-minute edit → confirm → reload
→ undo, and refuses a task modified after preview. This still uses local GoTrue/
PostgREST fixtures; no hosted browser acceptance is claimed.

Issue #74 agreement, Issue #55 drift reconciliation, external CI/Preview status
and independent QA/design review remain release gates. The preview now has account-local day timelines with original/selected columns
on desktop and a single-view toggle on mobile. Users can lock or unlock tasks
with exact task/lock version checks. These interfaces still require independent
design acceptance and hosted device verification. Therefore this is an experimental integration,
not completed Phase 0/Phase 1 or a production-ready Smart Calendar release.

### Local verification receipt

- Full suite: **562 tests / 50 files passed**.
- After adding the final SQL permission checks: all **8 migration-suite cases**
  passed, including every SQL regression file.
- `npm run typecheck`, `npm run lint` (zero findings), `npm run build`: passed.
- Chromium full workflow plus real Smart Calendar selective edit / confirm /
  refresh / undo / stale-device rejection: passed at 390px. The actual edited
  mobile preview screenshot was inspected for layout and horizontal overflow.
- Fresh PostgreSQL 17: snapshot owner/anonymous permission checks, ledger tests,
  observed dual-connection lock wait, rejected conflict, bounded explicit retry,
  CAS undo and rollback retaining tasks passed.
- GitHub GraphQL and REST PR creation returned `Forbidden`. No external CI or
  Vercel Preview acceptance is claimed for this combined branch.


## Calendar comparison and task protection

- The timeline is derived from the **current selection and manual edits**, not
  merely the original algorithm result. Deselecting restores the original slot;
  existing fixed and locked blocks remain visible. Dashed blocks identify edits.
- Day boundaries use account-local midnight. The axis uses elapsed minutes and
  shows UTC offsets, so repeated fall-back hours and 23/25-hour days are distinct.
  Overnight blocks are clipped to the selected day; overlapping originals use
  separate lanes. Full details remain in the accessible task forms.
- Overlap and five-minute break/work-window warnings provide immediate feedback.
  The database still checks deadlines, ownership, versions and all constraints
  before any write; client warnings do not authorize or bypass a commit.
- Changing a work window preserves the unsaved task edits but disables confirmation
  until a new preview is generated. Editing the window during a request is disabled.
- Task protection works for both timed tasks and Inbox tasks. Changing a lock
  explicitly clears the old preview. Unlocking a manual block does not convert
  it into a scheduler-owned placement; provenance is preserved.
- `set_calendar_task_lock` is SECURITY INVOKER, owner-scoped and serialized with
  the same owner gate as confirmation. It compares both the task timestamp and
  the existing lock creation timestamp. An old device cannot unlock a newer
  replacement lock (including lock/unlock/lock cycles). No task times are edited.
- The snapshot now includes `lock_versions` as exact timestamp strings. New RPCs
  are denied to anonymous callers; the AI/MCP interface is unchanged.

The newest migration can be disabled through the existing feature flag. Dropping
only `set_calendar_task_lock` disables its UI entrypoint; persisted locks stay
intact. Restoring the prior snapshot definition would remove version metadata and
requires keeping this UI disabled. Neither rollback requires deleting task data.

### Comparison and lock-control verification

- Full suite: **567 tests / 51 files passed**; typecheck, lint (zero findings)
  and production build passed.
- Comparison regressions cover selected/manual edits, deselection, fixed locks,
  collisions and break/window warnings, overlapping lanes, overnight clipping,
  and 23/25-hour daylight-saving days.
- SQL checks reject foreign/anonymous access, stale task timestamps and an old
  device trying to unlock a replacement lock. The PostgreSQL 17 dual-connection
  test observes the second lock request wait, then rejects its stale expectation
  without replacing the first lock. Existing confirm/undo/rollback tests pass.
- Chromium at 390px verifies lock persistence across refresh, exclusion of locked
  Inbox tasks, unlock/regenerate, timeline switching, manual edit reflection,
  work-window invalidation with retained edits, confirmation/reload/undo and stale
  device rejection. The updated mobile screenshot was inspected; no horizontal
  document overflow was detected.
- GitHub API access still returns Forbidden. No PR creation, remote CI, hosted
  migration, independent review or production acceptance is claimed.

### Canonical-contract follow-up

Public Issue #74 was read on 2026-11-05; the API remains inaccessible. Its explicit
concurrent-INSERT gate now has a real PostgreSQL regression: one connection inserts
an uncommitted overlapping task while another confirms a staged draft. A lock wait
is observed before the insert commits. Confirmation then rejects the new overlap,
leaves the selected task untouched, creates no receipt and does not increment the
plan revision. The full PostgreSQL concurrency/owner/rollback runner passed with
this additional case. This does not clear the separate hosted identity and release
gates documented in [the roadmap status](f2-roadmap-status.md).

### Interrupted confirmation and undo

Pending confirmation and undo identities survive reload in owner-keyed browser
storage. The client restores and validates the bounded UUID pairs before
enabling new planning controls. A pending undo keeps both its receipt and request
ID, so it remains retryable even when the server already committed the undo and
the latest-undoable receipt is now absent. Retrying checks the same server
operation; it does not create a second undo or advance the plan revision twice.
Successful verification removes the pending marker and legacy per-receipt key.

While an operation needs checking, new planning and lock edits are disabled.
The person can retry, or explicitly clear the local marker and check the calendar.
Clearing a marker does not cancel or roll back server changes. Browser storage
is not authoritative: GoTrue ownership, persisted receipts and SQL CAS still
control all writes. Malformed/oversized saved values are ignored. If storage is
blocked, same-page retry remains available; cross-reload recovery is unavailable.

The fixture browser regression deliberately returns a failed response after the
confirmation and undo have committed. It reloads and retries each original UUID
pair, checks one confirmation receipt and verifies undo replay leaves the plan
revision unchanged. This uses local fixture authentication and migrated SQL;
hosted and independent acceptance remain separate release conditions.

### F2-A03 reproducible scale and estimator evidence (2026-12-19)

Measured in GitHub CI on Node.js 24.24.0 / Linux using synthetic 14-day fixtures.
Each scale size has a warm-up and five measured runs; runtime is p50/p95.
Memory figures are sampled post-run heap/RSS and before/after deltas, **not peak
allocation measurements**.

| Tasks | Runtime p50 / p95 | Heap after p50 | RSS after p50 | Optimized coverage | Baseline coverage | Hard violations |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 5.59 / 6.07 ms | 16.08 MB | 87.00 MB | 100 / 100 (100%) | 100 / 100 (100%) | 0 |
| 500 | 11.63 / 12.79 ms | 18.96 MB | 92.40 MB | 175 / 500 (35%) | 175 / 500 (35%) | 0 |
| 1,000 | 12.80 / 19.90 ms | 18.77 MB | 94.15 MB | 173 / 1,000 (17%) | 175 / 1,000 (18%) | 0 |

For an additional fixed event, optimized incremental replanning moved **1**
accepted task at all three sizes; the baseline moved 82 / 175 / 173 respectively.
The independent QA oracle reported zero issues in all three cases. Coverage is
capacity- and deadline-constrained; the 500/1,000-task fixtures intentionally
contain more work than the 14-day availability can fit, so unplaced work is
expected rather than a constraint failure.

The chronological synthetic duration holdout evaluated 30 completed tasks:
3 cold-start and 27 history-supported predictions, MAE **15.87 min** versus
the 30-minute prior baseline MAE **30 min**, median absolute error 17 min, and
mean signed error -15.87 min. This is a deterministic synthetic regression,
not a claim about production-user accuracy. Real-user calibration still needs
a privacy-safe hosted evaluation and ongoing drift monitoring.

The CI run containing these measurements passed **619 tests / 59 files**,
typecheck, lint, production build, mobile checks and PostgreSQL 17 concurrency
regressions. Browser E2E is tracked separately on the exact candidate SHA.
