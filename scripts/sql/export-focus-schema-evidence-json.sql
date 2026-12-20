-- Sanitized, deterministic schema fingerprint export for Focus migration reconciliation.
-- Contains catalog metadata and hashes only; no application rows, tokens, notes or secrets.
with relations as (
  select c.oid,n.nspname as schema_name,c.relname as object_name,
         c.relrowsecurity as rls_enabled,c.relforcerowsecurity as rls_forced
  from pg_catalog.pg_class c
  join pg_catalog.pg_namespace n on n.oid=c.relnamespace
  where c.relkind in ('r','p','v','m')
    and (n.nspname in ('public','focus_internal') or (n.nspname='auth' and c.relname='users'))
), evidence as (
  select 'relation'::text as kind,schema_name,object_name,''::text as member,
    jsonb_build_object('rls_enabled',rls_enabled,'rls_forced',rls_forced) as details
  from relations
  union all
  select 'column',r.schema_name,r.object_name,a.attname,
    jsonb_build_object('type',pg_catalog.format_type(a.atttypid,a.atttypmod),
      'not_null',a.attnotnull,'identity',a.attidentity,
      'default_hash',md5(pg_catalog.pg_get_expr(d.adbin,d.adrelid)))
  from relations r
  join pg_catalog.pg_attribute a on a.attrelid=r.oid
  left join pg_catalog.pg_attrdef d on d.adrelid=r.oid and d.adnum=a.attnum
  where a.attnum>0 and not a.attisdropped and r.schema_name <> 'auth'
  union all
  select 'constraint',r.schema_name,r.object_name,c.conname,
    jsonb_build_object('validated',c.convalidated,
      'definition_hash',md5(pg_catalog.pg_get_constraintdef(c.oid)))
  from relations r join pg_catalog.pg_constraint c on c.conrelid=r.oid where r.schema_name <> 'auth'
  union all
  select 'index',r.schema_name,r.object_name,c.relname,
    jsonb_build_object('valid',i.indisvalid,
      'definition_hash',md5(pg_catalog.pg_get_indexdef(i.indexrelid)))
  from relations r
  join pg_catalog.pg_index i on i.indrelid=r.oid
  join pg_catalog.pg_class c on c.oid=i.indexrelid
  where r.schema_name <> 'auth'
  union all
  select 'trigger',r.schema_name,r.object_name,t.tgname,
    jsonb_build_object('enabled',t.tgenabled,
      'definition_hash',md5(pg_catalog.pg_get_triggerdef(t.oid)))
  from relations r join pg_catalog.pg_trigger t on t.tgrelid=r.oid
  where not t.tgisinternal
  union all
  select 'policy',p.schemaname,p.tablename,p.policyname,
    jsonb_build_object('command',p.cmd,'roles',p.roles,'mode',p.permissive,
      'using_hash',md5(p.qual),'check_hash',md5(p.with_check))
  from pg_catalog.pg_policies p
  join relations r on r.schema_name=p.schemaname and r.object_name=p.tablename
  union all
  select 'routine',n.nspname,p.proname,pg_catalog.pg_get_function_identity_arguments(p.oid),
    jsonb_build_object('owner',pg_catalog.pg_get_userbyid(p.proowner),
      'security_definer',p.prosecdef,'config',p.proconfig,
      'definition_hash',md5(pg_catalog.pg_get_functiondef(p.oid)),
      'anon_execute',pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE'),
      'authenticated_execute',pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE'),
      'service_role_execute',pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE'))
  from pg_catalog.pg_proc p
  join pg_catalog.pg_namespace n on n.oid=p.pronamespace
  where n.nspname in ('public','focus_internal') and p.prokind in ('f','p')
    and not exists (
      select 1 from pg_catalog.pg_depend d
      join pg_catalog.pg_extension e on e.oid=d.refobjid
      where d.classid='pg_catalog.pg_proc'::regclass
        and d.objid=p.oid
        and d.refclassid='pg_catalog.pg_extension'::regclass
        and d.deptype='e'
    )
  union all
  select 'table_access',r.schema_name,r.object_name,roles.role_name,
    jsonb_build_object(
      'select',pg_catalog.has_table_privilege(roles.role_name,r.oid,'SELECT'),
      'insert',pg_catalog.has_table_privilege(roles.role_name,r.oid,'INSERT'),
      'update',pg_catalog.has_table_privilege(roles.role_name,r.oid,'UPDATE'),
      'delete',pg_catalog.has_table_privilege(roles.role_name,r.oid,'DELETE'))
  from relations r
  cross join (values ('anon'),('authenticated'),('service_role')) as roles(role_name)
  where r.schema_name <> 'auth'
  union all
  select 'schema_access',n.nspname,n.nspname,roles.role_name,
    jsonb_build_object('usage',pg_catalog.has_schema_privilege(roles.role_name,n.oid,'USAGE'),
      'create',pg_catalog.has_schema_privilege(roles.role_name,n.oid,'CREATE'))
  from pg_catalog.pg_namespace n
  cross join (values ('anon'),('authenticated'),('service_role')) as roles(role_name)
  where n.nspname in ('public','auth','focus_internal')
  union all
  select 'extension',n.nspname,e.extname,e.extversion,
    jsonb_build_object('owner',pg_catalog.pg_get_userbyid(e.extowner))
  from pg_catalog.pg_extension e
  join pg_catalog.pg_namespace n on n.oid=e.extnamespace
)
select coalesce(jsonb_agg(jsonb_build_object(
  'kind',kind,'schema',schema_name,'object',object_name,'member',member,'details',details
) order by kind,schema_name,object_name,member),'[]'::jsonb)::text as evidence
from evidence;
