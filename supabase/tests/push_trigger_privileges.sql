-- The trigger must remain attached while its SECURITY DEFINER function is not an RPC for browser roles.
do $$ begin
 if has_function_privilege('anon','public.limit_push_devices()','execute') then raise exception 'Anonymous users can execute device-limit trigger function'; end if;
 if has_function_privilege('authenticated','public.limit_push_devices()','execute') then raise exception 'Authenticated users can execute device-limit trigger function'; end if;
 if not has_function_privilege('service_role','public.limit_push_devices()','execute') then raise exception 'Service role lost required trigger function privilege'; end if;
 if not exists(select 1 from pg_trigger where tgname='limit_push_devices' and tgrelid='public.push_devices'::regclass and not tgisinternal) then raise exception 'Device-limit trigger missing'; end if;
end $$;

-- EXECUTE is checked when a trigger is created, not for each row invocation.
-- Prove an authenticated owner write still runs the SECURITY DEFINER cap trigger.
begin;
select set_config('test.owner',(select id::text from auth.users order by id limit 1),true);
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('test.owner'),true);
insert into public.push_devices(id,user_id,expo_token,platform)
select gen_random_uuid(),current_setting('test.owner')::uuid,
       'ExpoPushToken[acl-'||g::text||']','ios'
from generate_series(1,10) g;
do $$ begin
 begin
  insert into public.push_devices(id,user_id,expo_token,platform)
  values(gen_random_uuid(),current_setting('test.owner')::uuid,'ExpoPushToken[acl-eleven]','ios');
  raise exception 'Device cap trigger did not reject the eleventh registration';
 exception when raise_exception then
  if sqlerrm='Device cap trigger did not reject the eleventh registration' then raise; end if;
  if sqlerrm not like 'At most 10 phones can be registered per account%' then raise; end if;
 end;
end $$;
reset role;
rollback;
