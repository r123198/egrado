# eGrado Free vs Pro

Status: agreed 2026-12-17, except the open items at the end.

## The idea

Free lets a teacher check papers and keep correct grades. Pro saves them hours:
unlimited classes, filling their E-Class Record, sending results to students,
and using the browser. Nothing that keeps grades correct or safe is locked.

## What's in each plan

| Feature | Free | Pro |
|---|---|---|
| Scanning papers | Unlimited | Unlimited |
| Answer keys and printing answer sheets | ✓ | ✓ |
| Classes (subject + section) | **Up to 3** | Unlimited |
| Students per class | Unlimited | Unlimited |
| Score sheet, attendance, attitude, bonus points | ✓ | ✓ |
| Grading system: default and editing weights | ✓ | ✓ |
| Grade summary in the app | ✓ | ✓ |
| CSV export | ✓ | ✓ |
| Cloud backup and sync between phones | ✓ | ✓ |
| Fill my E-Class Record (.xlsx) | — | ✓ |
| Student results links (links, QR codes, access code cards, email) | — | ✓ |
| Teacher web app | — | ✓ |
| Upload my grading system from Excel (coming soon) | — | ✓ |
| Future: Google Classroom, item analysis | — | ✓ |

Kept free on purpose:

- Editing grading weights: locking it would give free teachers wrong grades.
- Cloud backup: losing a term's grades is the worst thing that can happen to a
  teacher, and backup costs almost nothing.
- Unlimited scanning: the clearest difference from ZipGrade's free plan.

## Prices

| Plan | Founding teacher (subscribed by 31 July 2027) | Regular (from 1 August 2027) |
|---|---|---|
| Yearly | ₱499 | ₱799 |
| Monthly | ₱79 | ₱99 |

- Founding teachers keep their price for as long as their subscription keeps
  renewing. If it lapses and they come back after 31 July 2027, they pay the
  regular price.
- The founding prices are separate store products. They are taken off sale on
  1 August 2027, and existing subscribers keep renewing on them.
- Free trial: 14 days on the yearly plan, using the stores' own free-trial
  offer.
- Prices include 12% VAT. Apple and Google keep 15%.
- No lifetime plan (decided 2026-12-19): there is no data yet to price it.
  Look again after the first yearly renewals.

## When Pro ends (expires, cancelled or refunded)

- Nothing is deleted.
- Classes: the teacher picks which 3 stay active. The rest become read-only:
  they can be viewed and exported to CSV, but not scanned into or edited.
- Results links already shared stay open until their 3-month expiry. No new
  links can be made.
- Web app: read-only, with a "Renew Pro" prompt.
- Resubscribing restores everything immediately.

## Where Pro comes from

A teacher's Pro is one record in Firestore, and every surface (phone, web app,
admin) checks it. It can come from three places:

1. App store purchase, through RevenueCat writing to Firestore.
2. Admin grant, for testers and school licenses, with an end date. This uses
   the existing role system.
3. Web payment later (PayMongo or GCash), written to the same record.

Enforcement:

- In the Firestore rules: making results links, so the paywall can't be
  skipped by talking to Firestore directly.
- In the app: the class limit and the web app. These only use the teacher's
  own data.

## Open

1. Early testers: free Pro, and until when?
2. Results links: fully Pro, or 1 free link per class so students tell other
   teachers about eGrado? (Assumed fully Pro for now.)
3. Choosing the 3 classes to edit: any time (built this way), or limited
   (for example once a month) so a free teacher can't rotate through all
   their classes?

## Built so far (2026-12-17)

- Pro is `users/{uid}.proUntil` (timestamp) + `proSource`
  (`store` | `admin` | `web`), read by `lib/domain/plan.dart`.
- Admins give or take away Pro in Account → Accounts and roles → a
  teacher → Plan. Nobody can change their own Pro, and paid Pro can't be
  changed by an admin while it lasts (app and `firestore.rules`).
- The 3-class limit applies to Add a class, the setup guide and the Tests
  tab.
- After Pro ends, a teacher with more than 3 classes picks 3 to keep
  editing ("Choose classes to edit"); the rest are view-only: they can be
  opened, looked at, exported and deleted, but nothing in them changes.
  The choice is saved with the account and can be changed at any time.
- The teacher web app is view-only without Pro.
- Fill my E-Class Record needs Pro.
- `firestore.rules`: making or updating a results link needs Pro; stopping
  one doesn't. Tested in `test/rules/`.
- Buying: the eGrado Pro screen (Account → Plan, and every Pro note) shows
  the store's yearly and monthly plans and sells them itself (no paywall
  designed in RevenueCat). Manage my purchase opens RevenueCat's Customer
  Center.
  `functions/` copies the purchase onto the account (webhook + `syncPro`).
  Setup steps are in the README.
- Not yet: buying on the web (PayMongo/GCash), item analysis and Google
  Classroom (future Pro features).
