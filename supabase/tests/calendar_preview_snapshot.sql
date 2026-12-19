begin;
insert into auth.users(id,email) values
 ('a4000000-0000-4000-8000-000000000001','snapshot-a@test.invalid'),
 ('a4000000-0000-4000-8000-000000000002','snapshot-b@test.invalid');
insert into public.schedules(user_id,title,estimated_minutes) values
 ('a4000000-0000-4000-8000-000000000001','Snapshot owner A',30),
 ('a4000000-0000-4000-8000-000000000002','Snapshot owner B',30);
insert into public.schedules(id,user_id,title,estimated_minutes,is_done,completed_at) values
 ('a4000000-0000-4000-8000-000000000011','a4000000-0000-4000-8000-000000000001','Completed A',60,true,statement_timestamp()-interval '1 day'),
 ('a4000000-0000-4000-8000-000000000012','a4000000-0000-4000-8000-000000000002','Completed B',60,true,statement_timestamp()-interval '1 day');
insert into public.focus_sessions(user_id,schedule_id,started_at,ended_at,duration_sec,focus_mode,session_kind)
values
 ('a4000000-0000-4000-8000-000000000001','a4000000-0000-4000-8000-000000000011',statement_timestamp()-interval '1 day 1 hour',statement_timestamp()-interval '1 day',3600,'elapsed','focus'),
 ('a4000000-0000-4000-8000-000000000002','a4000000-0000-4000-8000-000000000012',statement_timestamp()-interval '1 day 1 hour',statement_timestamp()-interval '1 day',3600,'elapsed','focus');
do $$ begin
 if has_function_privilege('anon','public.calendar_preview_snapshot()','execute') then
   raise exception 'Anonymous snapshot access'; end if;
 if has_function_privilege('anon','public.stage_calendar_preview(jsonb,jsonb,bigint,text)','execute') then
   raise exception 'Anonymous staging access'; end if;
end $$;
set local role authenticated;
select set_config('request.jwt.claim.sub','a4000000-0000-4000-8000-000000000001',true);
do $$ declare snapshot jsonb; begin
 snapshot:=public.calendar_preview_snapshot();
 if snapshot->>'user_id'<>'a4000000-0000-4000-8000-000000000001'
   or jsonb_array_length(snapshot->'schedules')<>1
   or snapshot->'schedules'->0->>'title'<>'Snapshot owner A'
   or jsonb_typeof(snapshot->'revision')<>'string'
   or snapshot->>'revision'<>'0'
   or jsonb_typeof(snapshot->'historical_samples') is distinct from 'array'
   or jsonb_array_length(snapshot->'historical_samples') is distinct from 1
   or snapshot->'historical_samples'->0->>'schedule_id' is distinct from 'a4000000-0000-4000-8000-000000000011'
   or snapshot->'historical_samples'->0->>'minutes' is distinct from '60'
   or jsonb_typeof(snapshot->'accepted_blocks') is distinct from 'array'
   or jsonb_typeof(snapshot->'accepted_version_ids') is distinct from 'array' then
   raise exception 'Invalid owner snapshot or history aggregate'; end if;
end $$;
select set_config('request.jwt.claim.sub','a4000000-0000-4000-8000-000000000002',true);
do $$ declare snapshot jsonb; begin
 snapshot:=public.calendar_preview_snapshot();
 if jsonb_array_length(snapshot->'schedules')<>1
   or snapshot->'schedules'->0->>'title'<>'Snapshot owner B'
   or jsonb_typeof(snapshot->'historical_samples') is distinct from 'array'
   or jsonb_array_length(snapshot->'historical_samples') is distinct from 1
   or snapshot->'historical_samples'->0->>'schedule_id' is distinct from 'a4000000-0000-4000-8000-000000000012' then
   raise exception 'Snapshot leaked another owner'; end if;
end $$;
select set_config('request.jwt.claim.sub','',true);
do $$ begin
 if public.calendar_preview_snapshot() is not null then raise exception 'Missing identity returned data'; end if;
end $$;
rollback;
