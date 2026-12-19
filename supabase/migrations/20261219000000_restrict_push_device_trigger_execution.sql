-- Keep the SECURITY DEFINER device-limit trigger callable only by trusted roles.
-- The trigger continues to execute for table writes; browser roles must not invoke it as an RPC.
begin;
revoke all on function public.limit_push_devices() from public, anon, authenticated;
grant execute on function public.limit_push_devices() to postgres, service_role;
commit;
