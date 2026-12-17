// Checks firestore.rules for results links and Pro against a running
// emulator:
//   java -jar cloud-firestore-emulator.jar --port 8089 --rules firestore.rules
//   node --test test/rules
import assert from 'node:assert/strict';
import { test, before } from 'node:test';

const HOST = process.env.FIRESTORE_EMULATOR ?? 'http://127.0.0.1:8089';
const ROOT = 'projects/egrado-rules-test/databases/(default)';
const DOCS = `${HOST}/v1/${ROOT}/documents`;
const LINK = 'A'.repeat(24);
const KEY = 'a'.repeat(64);
const DAY = 24 * 3600 * 1000;

const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const token = (uid) => `${b64({ alg: 'none' })}.${b64({
  sub: uid, user_id: uid, aud: 'egrado-rules-test',
  iss: 'https://securetoken.google.com/egrado-rules-test',
  iat: 0, exp: 9999999999, firebase: { sign_in_provider: 'password' },
})}.`;
const as = (uid) => uid === null ? {}
  : { Authorization: `Bearer ${uid === 'owner' ? 'owner' : token(uid)}` };

async function call(uid, method, url, body) {
  const r = await fetch(url, {
    method, headers: { ...as(uid), 'Content-Type': 'application/json' },
    body: body && JSON.stringify(body),
  });
  return { status: r.status, text: await r.text() };
}
const get = (uid, path) => call(uid, 'GET', `${DOCS}/${path}`);
const del = (uid, path) => call(uid, 'DELETE', `${DOCS}/${path}`);
const commit = (uid, writes) =>
  call(uid, 'POST', `${DOCS}:commit`, { writes });

const name = (path) => `${ROOT}/documents/${path}`;
const s = (stringValue) => ({ stringValue });

function linkWrite(teacher, { id = LINK, expires = Date.now() + 90 * DAY, extra } = {}) {
  return {
    update: {
      name: name(`shares/${id}`),
      fields: {
        teacher: s(teacher), classId: s('c1'), className: s('Class'),
        scope: s('all'), title: s('Whole semester'),
        showsAnswers: { booleanValue: false },
        expiresAt: { timestampValue: new Date(expires).toISOString() },
        ...extra,
      },
    },
    updateTransforms: [{ fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' }],
  };
}
const reportWrite = (key = KEY, id = LINK, fields = { report: s('{}') }) => ({
  update: { name: name(`shares/${id}/students/${key}`), fields },
});

const ts = (ms) => ({ timestampValue: new Date(Date.now() + ms).toISOString() });
const pro = (ms, source = 'admin') => ({ proUntil: ts(ms), proSource: s(source) });
const NONE = { nullValue: null };

function account(uid, roles, { disabled = false, pro: plan = {} } = {}) {
  return {
    update: {
      name: name(`users/${uid}`),
      fields: {
        roles: { arrayValue: { values: roles.map(s) } },
        disabled: { booleanValue: disabled },
        ...plan,
      },
    },
  };
}

// An admin-style change to someone's Pro, as the app sends it.
function proChange(actor, target, fields) {
  return {
    update: {
      name: name(`users/${target}`),
      fields: { ...fields, updatedBy: s(actor) },
    },
    updateMask: { fieldPaths: [...Object.keys(fields), 'updatedBy'] },
    updateTransforms: [{ fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' }],
  };
}

before(async () => {
  await call('owner', 'DELETE',
    `${HOST}/emulator/v1/${ROOT}/documents`);
  const r = await commit('owner', [
    account('ana', ['teacher'], { pro: pro(DAY) }),
    account('ben', ['teacher']),
    account('off', ['teacher'], { disabled: true, pro: pro(DAY) }),
    account('old', ['teacher'], { pro: pro(-DAY) }),
    account('boss', ['teacher', 'admin']),
    account('paid', ['teacher'], { pro: pro(DAY, 'store') }),
  ]);
  assert.equal(r.status, 200, r.text);
  assert.equal((await commit('ana', [linkWrite('ana')])).status, 200);
});

test('a teacher sends a whole class at once', async () => {
  const reports = Array.from({ length: 99 }, (_, i) =>
    reportWrite(String(i).padStart(64, '0')));
  const r = await commit('ana', [...reports, reportWrite()]);
  assert.equal(r.status, 200, r.text);
});

test('a student with the key reads their results signed out', async () => {
  assert.equal((await get(null, `shares/${LINK}`)).status, 200);
  assert.equal((await get(null, `shares/${LINK}/students/${KEY}`)).status, 200);
});

test('a wrong code finds nothing', async () => {
  const r = await get(null, `shares/${LINK}/students/${'b'.repeat(64)}`);
  assert.equal(r.status, 404);
});

test('nobody but the teacher lists results or links', async () => {
  for (const uid of [null, 'ben', 'off']) {
    assert.equal((await get(uid, `shares/${LINK}/students`)).status, 403);
    assert.equal((await get(uid, 'shares')).status, 403);
  }
  assert.equal((await get('ana', `shares/${LINK}/students`)).status, 200);
});

test('a teacher finds their own links, and only theirs', async () => {
  const find = (uid, teacher) => call(uid, 'POST', `${DOCS}:runQuery`, {
    structuredQuery: {
      from: [{ collectionId: 'shares' }],
      where: { compositeFilter: { op: 'AND', filters: [
        { fieldFilter: { field: { fieldPath: 'teacher' }, op: 'EQUAL', value: s(teacher) } },
        { fieldFilter: { field: { fieldPath: 'classId' }, op: 'EQUAL', value: s('c1') } },
      ] } },
    },
  });
  assert.equal((await find('ana', 'ana')).status, 200);
  assert.equal((await find('ben', 'ana')).status, 403);
});

test('nobody else can change or stop a link', async () => {
  for (const uid of [null, 'ben', 'off']) {
    assert.equal((await commit(uid, [linkWrite('ana')])).status, 403);
    assert.equal((await commit(uid, [reportWrite()])).status, 403);
    assert.equal((await del(uid, `shares/${LINK}`)).status, 403);
    assert.equal((await del(uid, `shares/${LINK}/students/${KEY}`)).status, 403);
  }
  // Not even by claiming it.
  assert.equal((await commit('ben', [linkWrite('ben')])).status, 403);
});

test('links are refused for someone else, too long, or malformed', async () => {
  const id = 'B'.repeat(24);
  const bad = [
    linkWrite('ana', { id: 'short' }),
    linkWrite('ben', { id }),
    linkWrite('ana', { id, expires: Date.now() + 200 * DAY }),
    linkWrite('ana', { id, extra: { more: s('x') } }),
    reportWrite('not-a-hash'),
    reportWrite(KEY, LINK, { report: s('{}'), more: s('x') }),
    reportWrite(KEY, 'C'.repeat(24)),
  ];
  for (const write of bad) {
    assert.equal((await commit('ana', [write])).status, 403, JSON.stringify(write));
  }
  assert.equal((await commit('off', [linkWrite('off', { id })])).status, 403);
});

test('an expired link shows students nothing', async () => {
  const id = 'D'.repeat(24);
  const r = await commit('owner', [
    linkWrite('ana', { id, expires: Date.now() - DAY }), reportWrite(KEY, id),
  ]);
  assert.equal(r.status, 200, r.text);
  assert.equal((await get(null, `shares/${id}`)).status, 403);
  assert.equal((await get(null, `shares/${id}/students/${KEY}`)).status, 403);
  assert.equal((await get('ana', `shares/${id}`)).status, 200);
});

test('a stopped link shows nothing, even a leftover result', async () => {
  const id = 'E'.repeat(24);
  assert.equal((await commit('ana', [linkWrite('ana', { id })])).status, 200);
  assert.equal((await commit('ana', [reportWrite(KEY, id)])).status, 200);
  assert.equal((await del('ana', `shares/${id}`)).status, 200);
  assert.notEqual((await get(null, `shares/${id}`)).status, 200);
  assert.notEqual((await get(null, `shares/${id}/students/${KEY}`)).status, 200);
});

test('synced class data stays private', async () => {
  assert.equal((await get(null, 'users/ana/students/x')).status, 403);
  assert.equal((await get('ben', 'users/ana/students/x')).status, 403);
});

test('making or updating a link takes Pro', async () => {
  const id = 'F'.repeat(24);
  for (const uid of ['ben', 'old']) {
    assert.equal((await commit(uid, [linkWrite(uid, { id })])).status, 403, uid);
  }
  // A free teacher's link, made while they had Pro.
  assert.equal((await commit('owner', [linkWrite('ben', { id })])).status, 200);
  assert.equal((await commit('ben', [linkWrite('ben', { id })])).status, 403);
  assert.equal((await commit('ben', [reportWrite(KEY, id)])).status, 403);
  // Students still open it, and the teacher can still stop it.
  assert.equal((await get(null, `shares/${id}`)).status, 200);
  assert.equal((await del('ben', `shares/${id}`)).status, 200);
});

test('nobody gives themselves Pro', async () => {
  const self = {
    update: { name: name('users/ben'), fields: pro(DAY) },
    updateMask: { fieldPaths: ['proUntil', 'proSource'] },
  };
  assert.equal((await commit('ben', [self])).status, 403);
  assert.equal((await commit('boss', [proChange('boss', 'boss', pro(DAY))])).status, 403);
});

test('an admin gives and takes away Pro', async () => {
  assert.equal((await commit('boss', [proChange('boss', 'ben', pro(30 * DAY))])).status, 200);
  assert.equal(
    (await commit('boss', [proChange('boss', 'ben', { proUntil: NONE, proSource: NONE })])).status,
    200,
  );
});

test('only admins give Pro, only as admin Pro, never over paid Pro', async () => {
  assert.equal((await commit('ana', [proChange('ana', 'ben', pro(DAY))])).status, 403);
  assert.equal((await commit('boss', [proChange('boss', 'ben', pro(DAY, 'store'))])).status, 403);
  assert.equal(
    (await commit('boss', [proChange('boss', 'ben', { proUntil: ts(DAY), proSource: NONE })])).status,
    403,
  );
  assert.equal((await commit('boss', [proChange('boss', 'paid', pro(-DAY))])).status, 403);
});
