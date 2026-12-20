-- F2-B03: acquire the owner gate before any schedule tuple lock.
-- Statement-level gating serializes legacy direct DML before row-level locks;
-- the RPC also takes the gate before its initial SELECT FOR UPDATE.
-- service-role maintenance with no auth.uid() remains an explicit bypass.
begin;

create or replace function public.calendar_owner_statement_write_gate()
returns trigger language plpgsql security definer set search_path='' as $$
declare owner_id uuid;
begin
  owner_id:=auth.uid();
  if owner_id is null then return null; end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(owner_id::text,1029));
  return null;
end $$;

drop trigger if exists calendar_schedule_statement_write_gate on public.schedules;
create trigger calendar_schedule_statement_write_gate
  before insert or update or delete on public.schedules
  for each statement execute function public.calendar_owner_statement_write_gate();

drop trigger if exists calendar_focus_statement_write_gate on public.focus_sessions;
create trigger calendar_focus_statement_write_gate
  before insert or update or delete on public.focus_sessions
  for each statement execute function public.calendar_owner_statement_write_gate();

drop trigger if exists calendar_task_lock_statement_write_gate on public.calendar_task_locks;
create trigger calendar_task_lock_statement_write_gate
  before insert or update or delete on public.calendar_task_locks
  for each statement execute function public.calendar_owner_statement_write_gate();
revoke all on function public.calendar_owner_statement_write_gate() from public,anon,authenticated;

-- Authenticated requests are serialized by the statement trigger above.
-- Trusted service-role/database-owner maintenance has no single auth.uid();
-- explicitly bypass row-level advisory acquisition rather than taking it
-- after tuple locks in an ambiguous multi-owner batch.
create or replace function public.calendar_owner_write_gate()
returns trigger language plpgsql security definer set search_path='' as $$
declare owner_id uuid;
begin
  owner_id:=auth.uid();
  if owner_id is null then
    if tg_op='DELETE' then return old; end if;
    return new;
  end if;
  if tg_table_name='schedules' and tg_op='UPDATE' then
    if (new.scheduled_date,new.scheduled_time,new.estimated_minutes,new.is_done,new.deleted_at)
         is not distinct from
       (old.scheduled_date,old.scheduled_time,old.estimated_minutes,old.is_done,old.deleted_at)
    then return new; end if;
  elsif tg_table_name='focus_sessions' and tg_op='UPDATE' then
    if (new.focus_status,new.ended_at,new.schedule_id)
         is not distinct from (old.focus_status,old.ended_at,old.schedule_id)
    then return new; end if;
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(owner_id::text,1029));
  if tg_op='DELETE' then return old; end if;
  return new;
end $$;
revoke all on function public.calendar_owner_write_gate() from public,anon,authenticated;

create or replace function public.mutate_schedule(p_id uuid,p_expected timestamptz,p_patch jsonb,p_future boolean default false,p_revisions jsonb default '{}')
returns integer language plpgsql security invoker set search_path='' as $$
declare original public.schedules%rowtype; item public.schedules%rowtype; changed public.schedules%rowtype;
 count_changed integer:=0; zone text; key text; begin
 if auth.uid() is null or jsonb_typeof(p_patch)<>'object' then raise exception 'Invalid schedule request'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(auth.uid()::text,1029));
 for key in select jsonb_object_keys(p_patch) loop
  if key not in ('title','scheduled_date','scheduled_time','notes','priority','estimated_minutes','energy','project_id','skill_id','deadline','is_done','deleted_at','deferral_reason') then raise exception 'Unsupported schedule field'; end if;
 end loop;
 select * into original from public.schedules where id=p_id and user_id=auth.uid() for update;
 if not found then raise exception 'Schedule not found'; end if;
 if p_expected is null or original.updated_at<>p_expected then raise exception 'Schedule changed on another device' using errcode='40001'; end if;
 if p_future and (original.is_done or original.deleted_at is not null or original.scheduled_date is null or (p_patch ? 'scheduled_date' and p_patch->>'scheduled_date' is null)) then raise exception 'Choose an open dated occurrence for future edits'; end if;
 zone:=coalesce((select timezone from public.profiles where user_id=auth.uid()),'America/Toronto');
 for item in select * from public.schedules where user_id=auth.uid() and
  (id=p_id or (p_future and original.series_id is not null and series_id=original.series_id and not is_done and deleted_at is null and scheduled_date>=original.scheduled_date)) order by id for update loop
  if item.id<>p_id and ((p_revisions->>item.id::text)::timestamptz is distinct from item.updated_at) then raise exception 'A future occurrence changed; reload the series' using errcode='40001'; end if;
  changed:=jsonb_populate_record(item,case when item.id=p_id then p_patch else p_patch-'deadline' end);
  if item.id<>p_id and p_patch ? 'scheduled_date' then changed.scheduled_date:=item.scheduled_date+(changed.scheduled_date-original.scheduled_date); end if;
  if changed.scheduled_date is not null and changed.scheduled_time is not null and
   (((changed.scheduled_date+changed.scheduled_time) at time zone zone) at time zone zone) <> changed.scheduled_date+changed.scheduled_time then raise exception 'This local time does not exist because clocks change. Choose another time.'; end if;
  update public.schedules set title=changed.title,scheduled_date=changed.scheduled_date,scheduled_time=changed.scheduled_time,notes=changed.notes,priority=changed.priority,
   estimated_minutes=changed.estimated_minutes,energy=changed.energy,project_id=changed.project_id,skill_id=changed.skill_id,deadline=changed.deadline,
   is_done=changed.is_done,deleted_at=changed.deleted_at,deferral_reason=changed.deferral_reason,
   completed_at=case when changed.is_done then coalesce(item.completed_at,clock_timestamp()) else null end,
   deferral_count=item.deferral_count+case when item.scheduled_date is not null and changed.scheduled_date>item.scheduled_date then 1 else 0 end
   where id=item.id and user_id=auth.uid();
  count_changed:=count_changed+1;
 end loop;
 return count_changed;
end $$;
revoke all on function public.mutate_schedule(uuid,timestamptz,jsonb,boolean,jsonb) from public,anon;
grant execute on function public.mutate_schedule(uuid,timestamptz,jsonb,boolean,jsonb) to authenticated;

-- transition_focus also takes a row lock before its UPDATE triggers fire.
-- Acquire the owner gate first so focus transitions share the confirmation order.
create or replace function public.transition_focus(
  p_id uuid,p_revision integer,p_action text,p_note text default null,p_skill uuid default null
) returns public.focus_sessions language plpgsql security invoker set search_path='' as $$
declare
  session public.focus_sessions%rowtype;
  desired text;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  desired:=case p_action when 'pause' then 'paused' when 'resume' then 'running'
    when 'complete' then 'completed' when 'abandon' then 'abandoned' end;
  if desired is null or (p_note is not null and char_length(p_note)>200) then
    raise exception 'Invalid focus request';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(auth.uid()::text,1029));
  select * into session from public.focus_sessions
    where id=p_id and user_id=auth.uid() for update;
  if not found then raise exception 'Session not found'; end if;
  if session.focus_status=desired then return session; end if;
  if session.ended_at is not null or session.focus_revision<>p_revision or p_revision is null then
    raise exception 'Session changed on another device. Refresh before trying again.' using errcode='40001';
  end if;
  update public.focus_sessions set focus_status=desired,
    note=case when desired='completed' then nullif(btrim(p_note),'') else note end,
    skill_id=case when desired='completed' then coalesce(p_skill,skill_id) else skill_id end
    where id=p_id and user_id=auth.uid() returning * into session;
  return session;
end;
$$;
revoke all on function public.transition_focus(uuid,integer,text,text,uuid) from public,anon;
grant execute on function public.transition_focus(uuid,integer,text,text,uuid) to authenticated;
commit;
