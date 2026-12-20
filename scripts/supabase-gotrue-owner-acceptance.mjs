import assert from 'node:assert/strict';
import { createHash, randomUUID } from 'node:crypto';
import { createClient } from '@supabase/supabase-js';

const url = process.env.SUPABASE_URL;
const anonKey = process.env.SUPABASE_ANON_KEY;
const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
assert.equal(process.env.FOCUS_GOTRUE_ACCEPTANCE, '1', 'This test must be explicitly enabled by its isolated CI job');
assert.ok(url && anonKey && serviceKey, 'Local Supabase URL and keys are required');
const parsedUrl = new URL(url);
assert.ok(
  ['127.0.0.1', 'localhost', '[::1]'].includes(parsedUrl.hostname),
  'Refusing to run GoTrue owner acceptance against a non-loopback Supabase URL'
);

const authOptions = { auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false } };
const admin = createClient(url, serviceKey, authOptions);
const ownerAEmail = `focus-owner-a-${randomUUID()}@example.test`;
const ownerBEmail = `focus-owner-b-${randomUUID()}@example.test`;
const password = `Focus!${randomUUID()}aA1`;
let ownerAId;
let ownerBId;

function ok(label, error) {
  if (error) throw new Error(`${label}: ${error.code || 'unknown'} ${error.message}`);
}

async function createOwner(email) {
  const { data, error } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
  });
  ok('GoTrue admin.createUser', error);
  assert.ok(data.user?.id, 'GoTrue must return a user ID');
  const client = createClient(url, anonKey, authOptions);
  const signedIn = await client.auth.signInWithPassword({ email, password });
  ok('GoTrue signInWithPassword', signedIn.error);
  assert.equal(signedIn.data.user?.id, data.user.id, 'JWT identity must match the created owner');
  assert.ok(signedIn.data.session?.access_token, 'GoTrue must issue an access token');
  return { id: data.user.id, client };
}

try {
  const ownerA = await createOwner(ownerAEmail);
  ownerAId = ownerA.id;
  const ownerB = await createOwner(ownerBEmail);
  ownerBId = ownerB.id;

  // The auth.users trigger must create one profile per real GoTrue identity.
  const [profileA, profileB] = await Promise.all([
    ownerA.client.from('profiles').select('user_id').order('user_id'),
    ownerB.client.from('profiles').select('user_id').order('user_id'),
  ]);
  ok('Owner A profile read', profileA.error);
  ok('Owner B profile read', profileB.error);
  assert.deepEqual(profileA.data.map(row => row.user_id), [ownerAId]);
  assert.deepEqual(profileB.data.map(row => row.user_id), [ownerBId]);

  const [createdA, createdB] = await Promise.all([
    ownerA.client.from('schedules').insert({
      user_id: ownerAId,
      title: 'GoTrue owner A schedule',
      scheduled_date: '2027-06-15',
      scheduled_time: '09:00:00',
      estimated_minutes: 45,
    }).select('id,user_id,title,updated_at').single(),
    ownerB.client.from('schedules').insert({
      user_id: ownerBId,
      title: 'GoTrue owner B schedule',
      scheduled_date: '2027-06-15',
      scheduled_time: '10:00:00',
      estimated_minutes: 30,
    }).select('id,user_id,title,updated_at').single(),
  ]);
  ok('Owner A schedule insert', createdA.error);
  ok('Owner B schedule insert', createdB.error);
  const scheduleA = createdA.data;
  const scheduleB = createdB.data;

  const [visibleA, visibleB] = await Promise.all([
    ownerA.client.from('schedules').select('id,user_id,title').order('id'),
    ownerB.client.from('schedules').select('id,user_id,title').order('id'),
  ]);
  ok('Owner A schedule RLS read', visibleA.error);
  ok('Owner B schedule RLS read', visibleB.error);
  assert.deepEqual(visibleA.data.map(row => row.user_id), [ownerAId]);
  assert.deepEqual(visibleB.data.map(row => row.user_id), [ownerBId]);

  const hiddenA = await ownerB.client.from('schedules').select('id').eq('id', scheduleA.id);
  ok('Cross-owner schedule lookup', hiddenA.error);
  assert.deepEqual(hiddenA.data, [], 'Owner B must not read Owner A schedule');

  const forgedInsert = await ownerB.client.from('schedules').insert({
    user_id: ownerAId,
    title: 'Forged owner assignment',
    scheduled_date: '2027-06-16',
    scheduled_time: '11:00:00',
    estimated_minutes: 30,
  });
  assert.equal(forgedInsert.error?.code, '42501', 'Cross-owner schedule INSERT must fail RLS');

  const crossOwnerUpdate = await ownerB.client.from('schedules')
    .update({ title: 'Cross-owner modification' })
    .eq('id', scheduleA.id)
    .select('id');
  ok('Cross-owner schedule UPDATE', crossOwnerUpdate.error);
  assert.deepEqual(crossOwnerUpdate.data, [], 'RLS must hide the other owner from UPDATE');

  const crossOwnerRpc = await ownerB.client.rpc('mutate_schedule', {
    p_id: scheduleA.id,
    p_expected: scheduleA.updated_at,
    p_patch: { title: 'Cross-owner RPC modification' },
    p_future: false,
    p_revisions: {},
  });
  assert.ok(crossOwnerRpc.error, 'SECURITY INVOKER mutate_schedule must reject another owner');

  const [sessionA, sessionB] = await Promise.all([
    ownerA.client.from('focus_sessions').insert({
      user_id: ownerAId,
      schedule_id: scheduleA.id,
      started_at: new Date().toISOString(),
    }).select('id,user_id,schedule_id').single(),
    ownerB.client.from('focus_sessions').insert({
      user_id: ownerBId,
      schedule_id: scheduleB.id,
      started_at: new Date().toISOString(),
    }).select('id,user_id,schedule_id').single(),
  ]);
  ok('Owner A focus session insert', sessionA.error);
  ok('Owner B focus session insert', sessionB.error);

  const forgedSession = await ownerB.client.from('focus_sessions').insert({
    user_id: ownerBId,
    schedule_id: scheduleA.id,
    started_at: new Date().toISOString(),
  });
  assert.equal(forgedSession.error?.code, '42501', 'A user must not link a focus session to another owner schedule');

  const [sessionsA, sessionsB] = await Promise.all([
    ownerA.client.from('focus_sessions').select('id,user_id,schedule_id').order('id'),
    ownerB.client.from('focus_sessions').select('id,user_id,schedule_id').order('id'),
  ]);
  ok('Owner A focus session RLS read', sessionsA.error);
  ok('Owner B focus session RLS read', sessionsB.error);
  assert.deepEqual(sessionsA.data.map(row => row.user_id), [ownerAId]);
  assert.deepEqual(sessionsB.data.map(row => row.user_id), [ownerBId]);

  // Anonymous API role must have no direct table privileges, even though RLS remains enabled.
  // The narrow SECURITY DEFINER integration_api RPC is the only anonymous application entry point.
  const anonymous = createClient(url, anonKey, authOptions);
  const anonymousPrivateTables = [
    'profiles', 'projects', 'schedules', 'skills', 'focus_sessions', 'daily_reflections',
  ];
  for (const table of anonymousPrivateTables) {
    const { data, error } = await anonymous.from(table).select('*').limit(100);
    assert.equal(error?.code, '42501', `Anonymous direct SELECT on ${table} must be denied at the privilege layer`);
    assert.equal(data, null, `Anonymous direct SELECT on ${table} must return no data`);
  }

  const anonymousScheduleInsert = await anonymous.from('schedules').insert({
    user_id: ownerAId,
    title: 'Anonymous forged schedule',
    scheduled_date: '2027-06-17',
    scheduled_time: '12:00:00',
    estimated_minutes: 20,
  });
  assert.equal(anonymousScheduleInsert.error?.code, '42501', 'Anonymous schedule INSERT must be denied at the privilege layer');

  const anonymousSessionInsert = await anonymous.from('focus_sessions').insert({
    user_id: ownerAId,
    schedule_id: scheduleA.id,
    started_at: new Date().toISOString(),
  });
  assert.equal(anonymousSessionInsert.error?.code, '42501', 'Anonymous focus-session INSERT must be denied at the privilege layer');

  const anonymousUpdate = await anonymous.from('schedules')
    .update({ title: 'Anonymous cross-owner modification' })
    .eq('id', scheduleA.id)
    .select('id');
  assert.equal(anonymousUpdate.error?.code, '42501', 'Anonymous schedule UPDATE must be denied at the privilege layer');
  assert.equal(anonymousUpdate.data, null, 'Denied anonymous UPDATE must return no data');

  const anonymousDelete = await anonymous.from('schedules')
    .delete()
    .eq('id', scheduleA.id)
    .select('id');
  assert.equal(anonymousDelete.error?.code, '42501', 'Anonymous schedule DELETE must be denied at the privilege layer');
  assert.equal(anonymousDelete.data, null, 'Denied anonymous DELETE must return no data');

  // Sensitive tables have no anon SELECT grant; the narrow token RPC is the intended entry point.
  for (const table of ['integration_tokens', 'integration_activity', 'push_devices']) {
    const { error } = await anonymous.from(table).select('*').limit(1);
    assert.ok(error, `Anonymous role must not directly read ${table}`);
  }
  const anonymousRpc = await anonymous.rpc('integration_api', {
    p_token: 'invalid',
    p_operation: 'list_schedules',
    p_data: {},
  });
  ok('Anonymous integration API invalid-token response', anonymousRpc.error);
  assert.equal(anonymousRpc.data?.status, 401, 'The anonymous RPC must reject invalid bearer tokens');

  // A valid owner-created, read-scoped ft-token must still work through the sole anonymous RPC.
  const scopedToken = `ft_${randomUUID().replaceAll('-', '')}${randomUUID().replaceAll('-', '')}`;
  const tokenHash = createHash('sha256').update(scopedToken).digest('hex');
  const tokenRow = await ownerA.client.from('integration_tokens').insert({
    user_id: ownerAId,
    name: 'Anonymous RPC acceptance',
    token_hash: tokenHash,
    scope: 'read',
    expires_at: new Date(Date.now() + 60 * 60 * 1000).toISOString(),
  }).select('id').single();
  ok('Owner creates read-scoped integration token', tokenRow.error);
  const scopedRpc = await anonymous.rpc('integration_api', {
    p_token: scopedToken,
    p_operation: 'list_schedules',
    p_data: {},
  });
  ok('Anonymous integration API valid-token response', scopedRpc.error);
  assert.equal(scopedRpc.data?.status, 200, 'A valid read-scoped token must retain anonymous RPC access');
  assert.ok(Array.isArray(scopedRpc.data?.data), 'Scoped list_schedules must return a task array');
  assert.ok(scopedRpc.data.data.every(row => !('user_id' in row)), 'Scoped RPC must not expose owner IDs');

  const [finalA, finalB] = await Promise.all([
    ownerA.client.from('schedules').select('title').eq('id', scheduleA.id).single(),
    ownerB.client.from('schedules').select('title').eq('id', scheduleB.id).single(),
  ]);
  ok('Owner A final schedule check', finalA.error);
  ok('Owner B final schedule check', finalB.error);
  assert.equal(finalA.data.title, 'GoTrue owner A schedule');
  assert.equal(finalB.data.title, 'GoTrue owner B schedule');

  console.log('PASS: two independent GoTrue users signed in and received distinct JWT identities');
  console.log('PASS: profiles, schedules and focus_sessions are isolated by real PostgREST JWT/RLS');
  console.log('PASS: forged owner INSERT, cross-owner UPDATE/RPC and foreign schedule linkage are rejected');
} finally {
  // The runner is local-only and the stack is disposable; remove both test identities.
  if (ownerAId) {
    const { error } = await admin.auth.admin.deleteUser(ownerAId);
    if (error) throw new Error(`Cleanup Owner A: ${error.code || 'unknown'} ${error.message}`);
  }
  if (ownerBId) {
    const { error } = await admin.auth.admin.deleteUser(ownerBId);
    if (error) throw new Error(`Cleanup Owner B: ${error.code || 'unknown'} ${error.message}`);
  }
}
