import assert from 'node:assert/strict';
import { test } from 'node:test';

import { NEVER, eventAccounts, proChange, storeProEnd } from '../pro.js';

const NOW = new Date('2026-12-17T00:00:00Z');
const day = (n) => new Date(NOW.getTime() + n * 86_400_000);

function reply({ expires = day(30).toISOString(), grace, product = 'egrado_pro_yearly' } = {}) {
  return {
    subscriber: {
      entitlements: { egrado_pro: { expires_date: expires, product_identifier: product } },
      subscriptions: { [product]: { grace_period_expires_date: grace ?? null } },
    },
  };
}

test('store Pro ends when the entitlement does', () => {
  assert.deepEqual(storeProEnd(reply()), day(30));
});

test('a grace period keeps Pro open longer', () => {
  const end = storeProEnd(reply({ expires: day(-1).toISOString(), grace: day(15).toISOString() }));
  assert.deepEqual(end, day(15));
});

test('a lifetime purchase never ends', () => {
  assert.equal(storeProEnd(reply({ expires: null })), NEVER);
});

test('Test Store purchases only count when allowed', () => {
  const product = 'lifetime';
  const oneTime = (store) => ({
    subscriber: {
      entitlements: { egrado_pro: { expires_date: null, product_identifier: product } },
      subscriptions: {},
      non_subscriptions: { [product]: [{ store }] },
    },
  });
  assert.equal(storeProEnd(oneTime('test_store')), null);
  assert.equal(storeProEnd(oneTime('test_store'), { allowTestStore: true }), NEVER);
  assert.equal(storeProEnd(oneTime('app_store')), NEVER);

  const yearly = reply();
  yearly.subscriber.subscriptions.egrado_pro_yearly.store = 'test_store';
  assert.equal(storeProEnd(yearly), null);
  assert.deepEqual(storeProEnd(yearly, { allowTestStore: true }), day(30));
});

test('no entitlement, or nonsense, means no store Pro', () => {
  assert.equal(storeProEnd({ subscriber: { entitlements: {} } }), null);
  assert.equal(storeProEnd({}), null);
  assert.equal(storeProEnd(null), null);
  assert.equal(storeProEnd(reply({ expires: 'soon' })), null);
});

test('store Pro is written on a free account', () => {
  assert.deepEqual(proChange({ proUntil: null, proSource: null }, day(30), NOW), {
    proUntil: day(30),
    proSource: 'store',
  });
});

test('an admin grant that lasts longer is kept', () => {
  const admin = { proUntil: day(200), proSource: 'admin' };
  assert.equal(proChange(admin, day(30), NOW), null);
  assert.deepEqual(proChange(admin, day(400), NOW), { proUntil: day(400), proSource: 'store' });
});

test('renewals move the date; the same date writes nothing', () => {
  const paid = { proUntil: day(30), proSource: 'store' };
  assert.equal(proChange(paid, day(30), NOW), null);
  assert.deepEqual(proChange(paid, day(395), NOW), { proUntil: day(395), proSource: 'store' });
  // Expired or refunded: the earlier date is written too.
  assert.deepEqual(proChange(paid, day(-2), NOW), { proUntil: day(-2), proSource: 'store' });
});

test('paid Pro with no store Pro behind it ends now', () => {
  assert.deepEqual(proChange({ proUntil: day(30), proSource: 'store' }, null, NOW), {
    proUntil: NOW,
    proSource: 'store',
  });
  // Already over, admin-given, or free: left alone.
  assert.equal(proChange({ proUntil: day(-3), proSource: 'store' }, null, NOW), null);
  assert.equal(proChange({ proUntil: day(30), proSource: 'admin' }, null, NOW), null);
  assert.equal(proChange({ proUntil: null, proSource: null }, null, NOW), null);
});

test('webhook events name the accounts they touch, never anonymous ones', () => {
  assert.deepEqual(eventAccounts({ event: { app_user_id: 'u1', original_app_user_id: 'u1' } }), ['u1']);
  assert.deepEqual(
    eventAccounts({ event: { type: 'TRANSFER', transferred_from: ['$RCAnonymousID:abc', 'old'], transferred_to: ['new'] } }),
    ['old', 'new'],
  );
  assert.deepEqual(eventAccounts({ event: { app_user_id: '../users/x' } }), []);
  assert.deepEqual(eventAccounts({}), []);
});
