-- Regression: accepted task provenance must survive more than 200 later receipts.
-- Seed the ledger as a privileged fixture to isolate the snapshot's bounded lookup;
-- the production snapshot itself is executed as an authenticated owner below.
begin;
do $$
declare owner_id uuid;
begin
 select id into owner_id from auth.users order by id limit 1;
 if owner_id is null then raise exception 'Missing test owner'; end if;
 perform set_config('test.owner',owner_id::text,true);
 insert into public.schedules(id,user_id,title,scheduled_date,scheduled_time,estimated_minutes)
 select md5('receipt-boundary-task-'||g)::uuid,owner_id,'Receipt boundary '||g,
        date '2027-01-01'+(g-1),time '10:00',30
 from generate_series(1,201) g;
 insert into public.calendar_plan_state(user_id,revision) values(owner_id,201)
 on conflict(user_id) do update set revision=excluded.revision;
 insert into public.calendar_plan_drafts(id,user_id,base_revision,timezone,changes,availability)
 select md5('receipt-boundary-draft-'||g)::uuid,owner_id,g-1,'America/Toronto','[]'::jsonb,'[]'::jsonb
 from generate_series(1,201) g;
 insert into public.calendar_plan_receipts
   (id,user_id,draft_id,request_id,confirmed_revision,before_rows,after_rows,status)
 select md5('receipt-boundary-receipt-'||g)::uuid,owner_id,
        md5('receipt-boundary-draft-'||g)::uuid,
        md5('receipt-boundary-request-'||g)::uuid,g,'[]'::jsonb,
        jsonb_build_array(jsonb_build_object(
          'id',s.id,'updated_at',s.updated_at,'scheduled_date',s.scheduled_date,
          'scheduled_time',s.scheduled_time,'estimated_minutes',s.estimated_minutes)),
        'confirmed'
 from generate_series(1,201) g
 join public.schedules s on s.id=md5('receipt-boundary-task-'||g)::uuid;
end $$;
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('test.owner'),true);
do $$
declare snapshot jsonb; first_task uuid; first_receipt uuid; last_receipt uuid;
begin
 first_task:=md5('receipt-boundary-task-1')::uuid;
 first_receipt:=md5('receipt-boundary-receipt-1')::uuid;
 last_receipt:=md5('receipt-boundary-receipt-201')::uuid;
 snapshot:=public.calendar_preview_snapshot();
 if snapshot->>'version_id' is distinct from last_receipt::text then
   raise exception 'Global latest receipt token was not preserved';
 end if;
 if jsonb_array_length(snapshot->'accepted_blocks')<>201 then
   raise exception 'Expected 201 accepted blocks, got %',jsonb_array_length(snapshot->'accepted_blocks');
 end if;
 if not exists(select 1 from jsonb_array_elements(snapshot->'accepted_blocks') b
   where b->>'schedule_id'=first_task::text and b->>'version_id'=first_receipt::text) then
   raise exception 'Oldest accepted task lost provenance after 200 newer receipts';
 end if;
 if jsonb_array_length(snapshot->'accepted_version_ids')<>201 then
   raise exception 'Expected all 201 contributing receipt IDs';
 end if;
end $$;
rollback;
