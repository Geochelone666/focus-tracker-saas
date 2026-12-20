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


-- External ft-token writes must participate in the same owner gate as calendar actions.
create or replace function public.integration_api(p_token text, p_operation text, p_data jsonb default '{}')
returns jsonb language plpgsql security definer set search_path='' as $$
declare t public.integration_tokens%rowtype; s public.schedules%rowtype; result jsonb; lim integer; offst integer; zone text;
begin
 if p_token is null or p_token !~ '^ft_[a-f0-9]{64}$' then return jsonb_build_object('status',401,'error','Invalid or expired access key'); end if;
 select * into t from public.integration_tokens where token_hash=encode(sha256(convert_to(p_token,'UTF8')),'hex') for update;
 if not found or t.revoked_at is not null or t.expires_at <= now() then return jsonb_build_object('status',401,'error','Invalid or expired access key'); end if;
 if t.window_start > now()-interval '1 minute' and t.request_count >= 60 then return jsonb_build_object('status',429,'error','Rate limit exceeded. Retry in 60 seconds'); end if;
 update public.integration_tokens set last_used_at=now(), window_start=case when window_start <= now()-interval '1 minute' then now() else window_start end,
 request_count=case when window_start <= now()-interval '1 minute' then 1 else request_count+1 end where id=t.id;
 if p_operation is null or p_operation not in ('list_schedules','get_schedule','list_projects','list_skills','get_profile','create_schedule','update_schedule') then return jsonb_build_object('status',400,'error','Unknown operation'); end if;
 if p_operation in ('create_schedule','update_schedule') and t.scope <> 'write' then return jsonb_build_object('status',403,'error','This key is read-only'); end if;
 -- Anonymous ft-token writes have no auth.uid(); serialize explicitly by the token owner.
 -- Lock order: token row (above) -> owner gate -> schedule row (below).
 if p_operation in ('create_schedule','update_schedule') then
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(t.user_id::text,1029));
 end if;
 -- A subtransaction keeps validation failures from rolling back rate accounting.
 begin
 if p_operation='list_schedules' then
  lim=least(greatest(coalesce((p_data->>'limit')::integer,50),1),100); offst=greatest(coalesce((p_data->>'offset')::integer,0),0);
  select coalesce(jsonb_agg(to_jsonb(q)-'user_id'),'[]') into result from (
   select * from public.schedules where user_id=t.user_id
    and (coalesce((p_data->>'trash')::boolean,false) = (deleted_at is not null))
    and (not (p_data ? 'is_done') or is_done=(p_data->>'is_done')::boolean)
    and (not (p_data ? 'from') or scheduled_date >= (p_data->>'from')::date)
    and (not (p_data ? 'to') or scheduled_date <= (p_data->>'to')::date)
    and (not coalesce((p_data->>'inbox')::boolean,false) or scheduled_date is null)
   order by scheduled_date nulls first, id limit lim offset offst
  ) q;
 elsif p_operation='list_projects' then
  select coalesce(jsonb_agg(to_jsonb(q)-'user_id'),'[]') into result from (
   select * from public.projects where user_id=t.user_id order by id limit 100 offset greatest(coalesce((p_data->>'offset')::integer,0),0)
  ) q;
 elsif p_operation='list_skills' then
  -- Unlike task contents, skill data is deliberately limited to ID and name.
  -- Always scope discovery to the bearer key's owner.
  select coalesce(jsonb_agg(to_jsonb(q)),'[]') into result from (
   select id,name from public.skills where user_id=t.user_id order by name,id
   limit 100 offset greatest(coalesce((p_data->>'offset')::integer,0),0)
  ) q;
 elsif p_operation='get_profile' then
  select jsonb_build_object('timezone',timezone,'daily_focus_target_minutes',daily_focus_target_minutes) into result from public.profiles where user_id=t.user_id;
  result=coalesce(result,jsonb_build_object('timezone','America/Toronto','daily_focus_target_minutes',null));
 elsif p_operation='get_schedule' then
  select to_jsonb(x)-'user_id' into result from public.schedules x where id=(p_data->>'id')::uuid and user_id=t.user_id;
  if result is null then return jsonb_build_object('status',404,'error','Schedule not found'); end if;
 else
  if p_operation='update_schedule' then
   select * into s from public.schedules where id=(p_data->>'id')::uuid and user_id=t.user_id for update;
   if not found then return jsonb_build_object('status',404,'error','Schedule not found'); end if;
   if not (p_data ? 'expected_updated_at') or (p_data->>'expected_updated_at')::timestamptz is distinct from s.updated_at then
    return jsonb_build_object('status',409,'error','Schedule changed. Fetch it again before editing');
   end if;
  else s.id=gen_random_uuid(); s.user_id=t.user_id; s.priority='normal'; s.is_done=false; s.created_at=now(); s.updated_at=now(); end if;
  select * into s from jsonb_populate_record(s, p_data - array['id','user_id','created_at','updated_at','expected_updated_at','series_id','completed_at','deleted_at']);
  if p_data ? 'trashed' then s.deleted_at=case when (p_data->>'trashed')::boolean then now() else null end; end if;
  if s.title is null or char_length(btrim(s.title)) not between 1 and 120 or s.is_done is null or s.priority is null then raise exception 'Invalid schedule'; end if;
  if s.project_id is not null and not exists(select 1 from public.projects where id=s.project_id and user_id=t.user_id) then raise exception 'Invalid project'; end if;
  if s.skill_id is not null and not exists(select 1 from public.skills where id=s.skill_id and user_id=t.user_id) then raise exception 'Invalid skill'; end if;
  -- SECURITY DEFINER API writes run as postgres, so the web-only schedule
  -- trigger intentionally permits historical imports but cannot guard this API.
  -- Use the same timezone/fold policy as push scheduling and the calendar.
  if s.scheduled_date is not null and s.scheduled_time is not null then
   select coalesce((select z.name from public.profiles p
     join pg_catalog.pg_timezone_names z on z.name=p.timezone
     where p.user_id=t.user_id),'America/Toronto') into zone;
   if (((s.scheduled_date+s.scheduled_time) at time zone zone) at time zone zone)
       <> s.scheduled_date+s.scheduled_time then
    raise exception 'Nonexistent local plan time';
   end if;
  end if;
  s.completed_at=case when s.is_done then coalesce(s.completed_at,now()) else null end;
  if p_operation='create_schedule' then
   insert into public.schedules(id,user_id,title,scheduled_date,scheduled_time,deadline,notes,priority,estimated_minutes,energy,project_id,skill_id,is_done,completed_at)
   values(s.id,t.user_id,btrim(s.title),s.scheduled_date,s.scheduled_time,s.deadline,s.notes,s.priority,s.estimated_minutes,s.energy,s.project_id,s.skill_id,s.is_done,s.completed_at) returning * into s;
  else
   update public.schedules set title=btrim(s.title),scheduled_date=s.scheduled_date,scheduled_time=s.scheduled_time,notes=s.notes,priority=s.priority,
    estimated_minutes=s.estimated_minutes,energy=s.energy,project_id=s.project_id,skill_id=s.skill_id,deadline=s.deadline,is_done=s.is_done,completed_at=s.completed_at,deleted_at=s.deleted_at
    where id=s.id and user_id=t.user_id returning * into s;
  end if;
  insert into public.integration_activity(user_id,token_id,operation,schedule_id) values(t.user_id,t.id,p_operation,s.id);
  result=to_jsonb(s)-'user_id';
 end if;
 return jsonb_build_object('status',200,'data',result);
 exception when others then return jsonb_build_object('status',400,'error','Invalid request. Check field types, dates, and linked project/skill ownership'); end;
end $$;
revoke all on function public.integration_api(text,text,jsonb) from public, authenticated;
grant execute on function public.integration_api(text,text,jsonb) to anon;

commit;
