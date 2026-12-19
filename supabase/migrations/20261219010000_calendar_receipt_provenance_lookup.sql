-- Preserve accepted task provenance beyond the former 200-receipt scan window.
-- The partial GIN index makes per-task receipt lookup selective without loading
-- the entire ledger into each bounded owner snapshot.
begin;
create index if not exists calendar_receipts_confirmed_after_rows_gin
  on public.calendar_plan_receipts using gin (after_rows jsonb_path_ops)
  where status='confirmed';

create or replace function public.calendar_preview_snapshot() returns jsonb
language sql stable security invoker set search_path='' as $$
with owner as (select auth.uid() as id),
tasks as materialized (
  select s.* from public.schedules s, owner o
  where s.user_id=o.id and not s.is_done and s.deleted_at is null order by s.id limit 501
), accepted as (
  select s.id, matched_receipt.receipt_id, s.updated_at
  from tasks s
  cross join owner o
  cross join lateral (
    -- Apply the selective GIN lookup and latest-revision limit before the
    -- explicit owner check. schedule IDs are globally unique primary keys;
    -- retaining the owner predicate outside the limited subquery prevents
    -- cross-owner matches while keeping it from steering the planner toward
    -- a full owner/revision index scan for every task.
    select candidate.id as receipt_id
    from (
      select r.id,r.user_id,r.confirmed_revision
      from public.calendar_plan_receipts r
      where r.status='confirmed'
        and r.after_rows @> jsonb_build_array(jsonb_build_object('id',s.id))
        and exists (
          select 1 from jsonb_array_elements(r.after_rows) a
          where (a->>'id')::uuid=s.id
            and (a->>'updated_at')::timestamptz=s.updated_at
        )
      order by r.confirmed_revision desc
      limit 1
    ) candidate
    where candidate.user_id=o.id
  ) matched_receipt
), history as materialized (
  -- Return only bounded per-task aggregates, never raw focus-session rows/notes.
  select f.schedule_id, sum(f.duration_sec)::numeric as total_seconds,
    max(f.ended_at) as last_end
  from public.focus_sessions f
  join public.schedules completed
    on completed.id=f.schedule_id and completed.user_id=f.user_id
  cross join owner o
  where f.user_id=o.id and completed.is_done and completed.deleted_at is null
    and f.session_kind='focus' and f.focus_status='completed'
    and f.ended_at is not null and f.ended_at<=statement_timestamp()
    and f.duration_sec between 1 and 86400
  group by f.schedule_id
  having sum(f.duration_sec) between 60 and 86400
  order by max(f.ended_at) desc, f.schedule_id
  limit 200
)
select jsonb_build_object(
  'user_id',o.id,'captured_at',statement_timestamp(),
  'timezone',(select p.timezone from public.profiles p where p.user_id=o.id),
  'revision',coalesce((select s.revision::text from public.calendar_plan_state s where s.user_id=o.id),'0'),
  'work_preferences',(select jsonb_build_object('start',to_char(p.starts,'HH24:MI'),'end',to_char(p.finishes,'HH24:MI'),'revision',p.revision::text) from public.calendar_work_preferences p where p.user_id=o.id),
  'version_id',(select r.id from public.calendar_plan_receipts r,owner o where r.user_id=o.id order by r.confirmed_revision desc limit 1),
  'undo_receipt_id',(select r.id from public.calendar_plan_receipts r join public.calendar_plan_state s
    on s.user_id=r.user_id and s.revision=r.confirmed_revision cross join owner o
    where r.user_id=o.id and r.status='confirmed' order by r.confirmed_revision desc limit 1),
  'has_active_focus',exists(select 1 from public.focus_sessions f where f.user_id=o.id and f.ended_at is null),
  'schedules',coalesce((select jsonb_agg(to_jsonb(t) order by t.id) from tasks t),'[]'::jsonb),
  'historical_samples',coalesce((select jsonb_agg(jsonb_build_object(
    'user_id',o.id,'schedule_id',h.schedule_id,
    'minutes',round(h.total_seconds/60.0)::integer,
    'project_id',s.project_id,'skill_id',s.skill_id,'ended_at',h.last_end)
    order by h.last_end desc,h.schedule_id)
    from history h join public.schedules s on s.id=h.schedule_id and s.user_id=o.id),'[]'::jsonb),
  'accepted_ids',coalesce((select jsonb_agg(a.id order by a.id) from accepted a),'[]'::jsonb),
  'accepted_blocks',coalesce((select jsonb_agg(jsonb_build_object(
    'schedule_id',a.id,'version_id',a.receipt_id,'expected_updated_at',a.updated_at)
    order by a.id) from accepted a),'[]'::jsonb),
  'accepted_version_ids',coalesce((select jsonb_agg(distinct a.receipt_id order by a.receipt_id) from accepted a),'[]'::jsonb),
  'lock_versions',coalesce((select jsonb_object_agg(l.schedule_id,l.created_at) from public.calendar_task_locks l join tasks t on t.id=l.schedule_id where l.user_id=o.id),'{}'::jsonb),
  'locked_ids',coalesce((select jsonb_agg(l.schedule_id order by l.schedule_id)
    from public.calendar_task_locks l join tasks t on t.id=l.schedule_id where l.user_id=o.id),'[]'::jsonb)
) from owner o where o.id is not null;
$$;
commit;
