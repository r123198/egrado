// Pure rules for copying a RevenueCat subscription onto an eGrado account
// (users/{uid}.proUntil + proSource). No Firebase here, so it can be
// tested on its own: see test/pro.test.js and docs/pricing.md.

/** The RevenueCat entitlement that means eGrado Pro. */
export const ENTITLEMENT = 'egrado_pro';

/** Stands in for "never ends" (lifetime purchases). */
export const NEVER = new Date('2100-01-01T00:00:00Z');

const TEST_STORE = 'test_store';

const PAID = new Set(['store', 'web']);

/**
 * When the store's Pro ends, from RevenueCat's GET /v1/subscribers reply.
 * Null when the account never had the entitlement. A past date means it
 * ended (expired, cancelled at period end, or refunded).
 *
 * RevenueCat's Test Store sells for pretend money, and its key is in every
 * debug build, so those purchases only count with [allowTestStore].
 *
 * @param {object} reply RevenueCat's JSON: `{ subscriber: { ... } }`.
 * @param {{ allowTestStore?: boolean }} options
 * @returns {Date | null}
 */
export function storeProEnd(reply, { allowTestStore = false } = {}) {
  const subscriber = reply?.subscriber;
  const entitlement = subscriber?.entitlements?.[ENTITLEMENT];
  if (!entitlement) return null;
  if (!allowTestStore && storeOf(subscriber, entitlement) === TEST_STORE) return null;
  if (entitlement.expires_date == null) return NEVER;
  let end = parseDate(entitlement.expires_date);
  if (end == null) return null;
  // A billing problem: the store keeps Pro open during its grace period.
  const subscription = subscriber.subscriptions?.[entitlement.product_identifier];
  const grace = parseDate(subscription?.grace_period_expires_date);
  if (grace != null && grace > end) end = grace;
  return end;
}

/**
 * What to write on the account, or null to leave it. [current] is the
 * account's `{ proUntil: Date|null, proSource: string|null }`.
 *
 * - An admin's grant that lasts longer than the store's Pro is kept.
 * - With no store Pro, paid Pro already on the account ends now (it was
 *   refunded or moved to another account); anything else is left alone.
 *
 * @returns {{ proUntil: Date, proSource: 'store' } | null}
 */
export function proChange(current, storeEnd, now) {
  const until = current?.proUntil ?? null;
  const source = current?.proSource ?? null;
  if (storeEnd == null) {
    if (PAID.has(source) && until != null && until > now) {
      return { proUntil: now, proSource: source };
    }
    return null;
  }
  if (source === 'admin' && until != null && until >= storeEnd) return null;
  if (source === 'store' && until != null && until.getTime() === storeEnd.getTime()) {
    return null;
  }
  return { proUntil: storeEnd, proSource: 'store' };
}

/**
 * The eGrado accounts a RevenueCat webhook event is about. Anonymous
 * RevenueCat ids (never signed in) are skipped.
 *
 * @param {object} body The webhook's JSON: `{ event: { ... } }`.
 * @returns {string[]}
 */
export function eventAccounts(body) {
  const event = body?.event ?? {};
  const ids = [
    event.app_user_id,
    event.original_app_user_id,
    ...(event.transferred_from ?? []),
    ...(event.transferred_to ?? []),
  ];
  return [...new Set(ids.filter(isAccountId))];
}

/** The store that sold [entitlement]: a subscription or a one-time purchase. */
function storeOf(subscriber, entitlement) {
  const product = entitlement.product_identifier;
  return subscriber.subscriptions?.[product]?.store
    ?? subscriber.non_subscriptions?.[product]?.at(-1)?.store;
}

function isAccountId(id) {
  return typeof id === 'string'
    && id.length > 0
    && id.length <= 128
    && !id.startsWith('$RCAnonymousID')
    && !id.includes('/');
}

function parseDate(value) {
  if (typeof value !== 'string') return null;
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? null : date;
}
