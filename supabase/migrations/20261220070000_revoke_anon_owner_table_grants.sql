begin;

-- Owner-scoped tables are accessed directly only after a user authenticates.
-- Anonymous integrations use the narrowly scoped SECURITY DEFINER RPC instead.
revoke all privileges on table
  public.profiles,
  public.projects,
  public.schedules,
  public.skills,
  public.focus_sessions,
  public.daily_reflections
from anon;

-- Fail the migration if the intended API boundary is not preserved.
do $$
declare
  table_name text;
  privilege_name text;
begin
  foreach table_name in array array[
    'profiles',
    'projects',
    'schedules',
    'skills',
    'focus_sessions',
    'daily_reflections'
  ] loop
    foreach privilege_name in array array['SELECT','INSERT','UPDATE','DELETE'] loop
      if has_table_privilege('anon', format('public.%I', table_name), privilege_name) then
        raise exception 'anon still has % on public.%', privilege_name, table_name;
      end if;
    end loop;
  end loop;

  if not has_schema_privilege('anon', 'public', 'USAGE') then
    raise exception 'anon must retain public schema USAGE for the scoped integration RPC';
  end if;

  if not has_function_privilege('anon', 'public.integration_api(text,text,jsonb)', 'EXECUTE') then
    raise exception 'anon must retain EXECUTE on the scoped integration_api RPC';
  end if;
end
$$;

commit;
