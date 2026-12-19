// Replay main-branch migrations in a disposable PostgreSQL service and export sanitized catalog evidence.
import { mkdirSync, readdirSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { resolve } from 'node:path';
import assert from 'node:assert/strict';

const args=['-X','-q','-A','-t','-v','ON_ERROR_STOP=1','-v','VERBOSITY=verbose',
  '-h',process.env.PGHOST||'127.0.0.1','-p',process.env.PGPORT||'5432',
  '-U',process.env.PGUSER||'postgres','-d',process.env.PGDATABASE||'focus_calendar_ci'];
const env={...process.env,PGPASSWORD:process.env.PGPASSWORD||'test-only-password'};
function sql(source){
  const r=spawnSync('psql',args,{input:source,encoding:'utf8',env,timeout:60000});
  if(r.status!==0)throw Error('psql error: '+r.stderr+'\\n'+r.stdout);
}
function sqlFile(file){
  const r=spawnSync('psql',[...args,'-f',file],{encoding:'utf8',env,timeout:120000});
  if(r.status!==0)throw Error(file+': '+r.stderr+'\\n'+r.stdout);
}
function sqlFileOutput(file){
  const r=spawnSync('psql',[...args,'-f',file],{encoding:'utf8',env,timeout:120000});
  if(r.status!==0)throw Error(file+': '+r.stderr+'\\n'+r.stdout);
  return r.stdout.trim();
}

sql([
  'create role anon; create role authenticated; create role service_role bypassrls;',
  'create schema auth; create table auth.users (id uuid primary key,email text);',
  "create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid $$;",
  'grant usage on schema auth,public to anon,authenticated,service_role;',
  'grant execute on function auth.uid() to anon,authenticated;',
  'alter default privileges in schema public grant all on tables to anon,authenticated,service_role;',
  'alter default privileges in schema public grant execute on functions to anon,authenticated,service_role;'
].join('\\n'));

const migrationsDir=resolve(process.argv[2]||'main-baseline/supabase/migrations');
const files=readdirSync(migrationsDir).filter(name=>name.endsWith('.sql')).sort();
assert.ok(files.length>0,'Main migration directory must not be empty');
for(const file of files){
  sqlFile(resolve(migrationsDir,file));
  console.log('Migrated main baseline',file);
}
const evidence=sqlFileOutput(resolve('scripts/sql/export-focus-schema-evidence-json.sql'));
const parsed=JSON.parse(evidence);
assert.ok(Array.isArray(parsed),'Schema evidence export must be a JSON array');
mkdirSync('test-artifacts',{recursive:true});
writeFileSync('test-artifacts/f2-main-schema-evidence.json',evidence+'\\n');
console.log('PostgreSQL main-baseline schema evidence SHA256:',
  createHash('sha256').update(evidence).digest('hex'),'records:',parsed.length,'migrations:',files.length);
