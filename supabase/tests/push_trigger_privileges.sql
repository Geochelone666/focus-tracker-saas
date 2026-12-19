-- The trigger must remain attached while its SECURITY DEFINER function is not an RPC for browser roles.
do $$ begin
 if has_function_privilege('anon','public.limit_push_devices()','execute') then raise exception 'Anonymous users can execute device-limit trigger function'; end if;
 if has_function_privilege('authenticated','public.limit_push_devices()','execute') then raise exception 'Authenticated users can execute device-limit trigger function'; end if;
 if not has_function_privilege('service_role','public.limit_push_devices()','execute') then raise exception 'Service role lost required trigger function privilege'; end if;
 if not exists(select 1 from pg_trigger where tgname='limit_push_devices' and tgrelid='public.push_devices'::regclass and not tgisinternal) then raise exception 'Device-limit trigger missing'; end if;
end $$;
