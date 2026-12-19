-- Regression: accepted task provenance must survive more than 200 later receipts.
-- Also exercise the partial GIN index with a larger unrelated-owner ledger.
-- Seed the ledger as a privileged fixture; execute the snapshot as an authenticated owner.
begin;
do $fixture$
declare owner_id uuid; noise_owner uuid;
begin
 select id into owner_id from auth.users order by id limit 1;
 select id into noise_owner from auth.users where id<>owner_id order by id limit 1;
 if owner_id is null or noise_owner is null then raise exception 'Missing test owner fixtures'; end if;
 perform set_config('test.owner',owner_id::text,true);
 perform set_config('test.noise_owner',noise_owner::text,true);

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

 -- Add 10k unrelated confirmed receipts for another owner so a selective
 -- JSONB containment lookup has a meaningful index-vs-scan choice.
 insert into public.calendar_plan_state(user_id,revision) values(noise_owner,10000)
 on conflict(user_id) do update set revision=excluded.revision;
 insert into public.calendar_plan_drafts(id,user_id,base_revision,timezone,changes,availability)
 select md5('receipt-noise-draft-'||g)::uuid,noise_owner,g-1,'America/Toronto','[]'::jsonb,'[]'::jsonb
 from generate_series(1,10000) g;
 insert into public.calendar_plan_receipts
   (id,user_id,draft_id,request_id,confirmed_revision,before_rows,after_rows,status)
 select md5('receipt-noise-receipt-'||g)::uuid,noise_owner,
        md5('receipt-noise-draft-'||g)::uuid,
        md5('receipt-noise-request-'||g)::uuid,g,'[]'::jsonb,
        jsonb_build_array(jsonb_build_object(
          'id',md5('receipt-noise-task-'||g)::uuid,'updated_at',statement_timestamp())),
        'confirmed'
 from generate_series(1,10000) g;

 -- Also stress the exact owner-scoped lookup with 10k receipts belonging to
 -- the same owner. Other-owner noise alone can make the B-tree owner index look
 -- artificially selective while hiding per-owner ledger growth.
 update public.calendar_plan_state set revision=10201 where user_id=owner_id;
 insert into public.calendar_plan_drafts(id,user_id,base_revision,timezone,changes,availability)
 select md5('receipt-same-owner-noise-draft-'||g)::uuid,owner_id,201+g-1,
        'America/Toronto','[]'::jsonb,'[]'::jsonb
 from generate_series(1,10000) g;
 insert into public.calendar_plan_receipts
   (id,user_id,draft_id,request_id,confirmed_revision,before_rows,after_rows,status)
 select md5('receipt-same-owner-noise-receipt-'||g)::uuid,owner_id,
        md5('receipt-same-owner-noise-draft-'||g)::uuid,
        md5('receipt-same-owner-noise-request-'||g)::uuid,201+g,'[]'::jsonb,
        jsonb_build_array(jsonb_build_object(
          'id',md5('receipt-same-owner-noise-task-'||g)::uuid,'updated_at',statement_timestamp())),
        'confirmed'
 from generate_series(1,10000) g;
end $fixture$;

analyze public.calendar_plan_receipts;
explain (analyze, buffers)
select r.id
from public.calendar_plan_receipts r
where r.user_id=current_setting('test.owner')::uuid
  and r.status='confirmed'
  and r.after_rows @> jsonb_build_array(jsonb_build_object(
    'id',md5('receipt-boundary-task-1')::uuid
  ));

-- Deterministically assert that the partial GIN index is planner-eligible.
set local enable_seqscan=off;
do $$
declare plan jsonb; owner_id uuid; first_task uuid;
begin
 owner_id:=current_setting('test.owner')::uuid;
 first_task:=md5('receipt-boundary-task-1')::uuid;
 execute format(
   'explain (format json) select r.id from public.calendar_plan_receipts r '||
   'where r.user_id=%L::uuid and r.status=''confirmed'' and r.after_rows @> %L::jsonb',
   owner_id,jsonb_build_array(jsonb_build_object('id',first_task))::text
 ) into plan;
 if plan::text not like '%calendar_receipts_confirmed_after_rows_gin%' then
   raise exception 'Receipt provenance query cannot use the confirmed-after_rows GIN index: %',plan;
 end if;
 raise notice 'Receipt provenance GIN index eligibility PASS';
end $$;
reset enable_seqscan;

set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('test.owner'),true);

-- Explain the exact per-task lateral lookup shape used by
-- calendar_preview_snapshot, not only a single stand-alone GIN probe.
\\echo FULL_LOOKUP_PLAN_BEGIN
explain (analyze, buffers)
with owner as (select auth.uid() as id),
tasks as materialized (
  select s.id,s.updated_at from public.schedules s,owner o
  where s.user_id=o.id and not s.is_done and s.deleted_at is null
  order by s.id limit 501
)
select s.id,matched_receipt.receipt_id,s.updated_at
from tasks s
cross join owner o
cross join lateral (
  with candidate_receipts as materialized (
    select r.id,r.user_id,r.confirmed_revision,r.after_rows
    from public.calendar_plan_receipts r
    where r.status='confirmed'
      and r.after_rows @> jsonb_build_array(jsonb_build_object('id',s.id))
  )
  select r.id as receipt_id
  from candidate_receipts r
  where r.user_id=o.id
    and exists (
      select 1 from jsonb_array_elements(r.after_rows) a
      where (a->>'id')::uuid=s.id
        and (a->>'updated_at')::timestamptz=s.updated_at
    )
  order by r.confirmed_revision desc
  limit 1
) matched_receipt;
\\echo FULL_LOOKUP_PLAN_END

do $snap$
declare snapshot jsonb; first_task uuid; first_receipt uuid; last_receipt uuid;
begin
 first_task:=md5('receipt-boundary-task-1')::uuid;
 first_receipt:=md5('receipt-boundary-receipt-1')::uuid;
 last_receipt:=md5('receipt-boundary-receipt-201')::uuid;
 snapshot:=public.calendar_preview_snapshot();
 if snapshot->>'version_id' is distinct from md5('receipt-same-owner-noise-receipt-10000')::uuid::text then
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
end $snap$;
rollback;
