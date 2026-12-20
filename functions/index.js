// Copies Pro bought in the App Store or Google Play (through RevenueCat)
// onto the eGrado account, where the app and firestore.rules read it.
//
//   revenueCatWebhook  RevenueCat calls this whenever a subscription
//                      changes (bought, renewed, cancelled, refunded).
//   syncPro            The app calls this right after a purchase or
//                      restore, so Pro shows at once.
//
// Both ask RevenueCat's API for the account's current Pro rather than
// trusting what they were sent. Secrets (set once, see README):
//   firebase functions:secrets:set REVENUECAT_WEBHOOK_AUTH
//   firebase functions:secrets:set REVENUECAT_SECRET_KEY

import { timingSafeEqual } from 'node:crypto';

import { initializeApp } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { setGlobalOptions } from 'firebase-functions/v2';
import { HttpsError, onCall, onRequest } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions';
import { defineBoolean, defineSecret } from 'firebase-functions/params';

import { eventAccounts, proChange, storeProEnd } from './pro.js';

initializeApp();
setGlobalOptions({ region: 'asia-southeast1', maxInstances: 5 });

const webhookAuth = defineSecret('REVENUECAT_WEBHOOK_AUTH');
const secretKey = defineSecret('REVENUECAT_SECRET_KEY');

// Set to true in functions/.env only while testing with RevenueCat's Test
// Store: it lets pretend purchases give real Pro.
const allowTestStore = defineBoolean('ALLOW_TEST_STORE', { default: false });

const REVENUECAT = 'https://api.revenuecat.com/v1/subscribers/';
const TIMEOUT_MS = 10_000;

/** The account's store Pro, as RevenueCat has it now. */
async function fetchStoreEnd(uid) {
  const response = await fetch(REVENUECAT + encodeURIComponent(uid), {
    headers: { Authorization: `Bearer ${secretKey.value()}` },
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (response.status === 404) return null;
  if (!response.ok) throw new Error(`RevenueCat replied ${response.status}`);
  return storeProEnd(await response.json(), { allowTestStore: allowTestStore.value() });
}

/** Brings users/{uid} in line with the store. Skips unknown accounts. */
async function syncAccount(uid) {
  const storeEnd = await fetchStoreEnd(uid);
  const ref = getFirestore().collection('users').doc(uid);
  await getFirestore().runTransaction(async (tx) => {
    const doc = await tx.get(ref);
    if (!doc.exists) return;
    const data = doc.data();
    const current = {
      proUntil: data.proUntil instanceof Timestamp ? data.proUntil.toDate() : null,
      proSource: typeof data.proSource === 'string' ? data.proSource : null,
    };
    const change = proChange(current, storeEnd, new Date());
    if (change == null) return;
    tx.update(ref, {
      proUntil: Timestamp.fromDate(change.proUntil),
      proSource: change.proSource,
    });
    logger.info('Pro updated', { uid, until: change.proUntil.toISOString() });
  });
}

function sameSecret(given, expected) {
  const a = Buffer.from(String(given ?? ''));
  const b = Buffer.from(expected);
  return a.length === b.length && timingSafeEqual(a, b);
}

export const revenueCatWebhook = onRequest(
  { secrets: [webhookAuth, secretKey], invoker: 'public' },
  async (req, res) => {
    if (req.method !== 'POST') {
      res.status(405).send('POST only');
      return;
    }
    if (!sameSecret(req.get('Authorization'), webhookAuth.value())) {
      res.status(401).send('Not allowed');
      return;
    }
    try {
      for (const uid of eventAccounts(req.body)) {
        await syncAccount(uid);
      }
      res.status(200).send('ok');
    } catch (error) {
      // A non-2xx reply makes RevenueCat try again later.
      logger.error('Webhook failed', error);
      res.status(500).send('Try again');
    }
  },
);

export const syncPro = onCall({ secrets: [secretKey] }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in first.');
  try {
    await syncAccount(uid);
    return { ok: true };
  } catch (error) {
    logger.error('syncPro failed', error);
    throw new HttpsError('unavailable', 'Could not reach the store. Try again.');
  }
});
