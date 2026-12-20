# eGrado

Check bubble answer sheets with a phone camera. The app reads every answer,
finds the student, works out the score, and saves it. Teachers never type a
grade.

Runs on Android phones, iPhones, and tablets. Everything is stored on the
device and can be exported to Excel.

## App flow

1. **Welcome tour** (first launch only): four short pages with Skip and
   Next. You can see it again from Account → *How eGrado works*.
2. **Sign in** with Google, or with email and password (create an account,
   reset a forgotten password). Errors are written in plain language.
3. **Bottom tabs**: **Tests** (every test, newest first), **Classes**, and
   **Account**. Each tab keeps its own history, so the tab bar stays
   visible while you move around inside it.
4. **Inside a test**, a bottom action bar works like ZipGrade's:
   **Key · Print · Scan · Export · Edit**, with Scan raised in the middle.
   Buttons never go grey. If one can't act yet, it says why and offers the
   next step (for example, Scan before the key exists opens the key).

Each signed-in teacher gets their own database file on the device, so
teachers who share a tablet never see each other's classes.

## How a teacher uses it

1. **Add a class** and add the students. Type or paste one student per line
   (`Name | Student ID | email`, or columns pasted straight from Excel), or
   fill the box from **Open a class list file** (E-Class Record, SF1, any
   .xlsx or .csv: columns are found by their headers), **Read names from a
   photo**, or **Copy from another class**. A blank CSV template can be
   downloaded for teachers with no list yet. The students land in the box
   to be checked before saving; names already in the class are left out,
   and a repeated Student ID blocks saving. Each student gets a number.
2. **New test.** Choose how many questions (up to 60) and how many choices
   (A–C, A–D or A–E).
3. **Set the answer key.** Tap the letters, or shade one sheet with the right
   answers and scan it.
4. **Print answer sheets.** Print *one per student* (name printed and number
   already shaded, so it can't be shaded wrong) or blank sheets.
5. **Check papers.** Photograph each sheet. The app shows the student, the
   score, and every answer, with unclear marks in yellow. Tap **Save score**,
   and the camera opens for the next paper.
6. **Export.** This makes a spreadsheet (CSV, opens in Excel or Google Sheets)
   with each student's score, percent, and every answer.

Fixing the answer key later re-grades every saved paper automatically.

## Sharing results with students

A class's **Share results** row (also a button on each checked test) makes a web link for
one test or activity, one term, or the whole semester. Students need no app:
they open the link, type their Student ID (or class number) and the personal
code from their code card, and see only their own breakdown of scores,
attendance and grades. Links can be copied, shared or emailed, show the scores
as of the last **Update scores**, expire after 3 months, and can be stopped
anytime.

- The student page is plain HTML in `web/r/`; `flutter build web` includes it.
- Results live in Firestore under `shares/` (see `firestore.rules`).
- Page tests: `node --test test/web`. Rules tests need the Firestore emulator:
  see `test/rules/`.

## Grades and the E-Class Record

Each test can **count toward** a term (or quarter) as Written Work, a
Performance Task, or an exam (Summative Test 1, Summative Test 2, Term Exam,
or the DO 8 Quarterly Assessment). Set it when you create or edit a test.

- **Grades** (from the class screen) shows each learner's term grade, worked
  out with the DepEd rules: DO 015, s. 2026 (three terms, adjusted
  transmutation table for SY 2026-2027, zero-based from SY 2027-2028), the
  Grade 12 rule for SY 2026-2027 (DO 8 weights with the adjusted table), or
  DO 8, s. 2015 for schools still on quarters. Pick the subject once per
  class so the app knows the weights.
- **Fill my E-Class Record** opens the teacher's own class record (.xlsx),
  matches learners by name, and writes each test's Highest Possible Score and
  raw scores into the right term and column. The class record's own formulas
  then compute PS, WS and the term grade. Filling again updates the same
  columns; columns the teacher typed into by hand are never overwritten.

- **College grading** is the other set of rules a class can follow: Prelim,
  Midterm and Finals on the 1.00–5.00 scale. A term's score is ⅔ class
  standing (70% quizzes and activities, 30% assignments) plus ⅓ exam, every
  quiz counts the same whatever its length, and from Midterm on the grade is
  ⅓ the previous grade plus ⅔ the term's own score. Tap **Change categories
  and weights** to match the syllabus: rename, add or remove categories, set
  their weights, and choose whether a term builds on the one before. The
  edited rules are saved with the class.

**DepEd or college** is asked once, when a teacher adds their first class, and
kept per teacher. It decides how new classes are set up and which rules the
grading sheet offers; the two are never mixed. A teacher is one or the other,
so switching under Account → *I teach* starts over: after a warning that names
what will be lost, every class, student, test and score is deleted in one
step (all or nothing) and every open screen is closed. A college class is ready to grade the moment it is added.

Grading rules are data, not code: a `GradingScheme` (`lib/grading/`) holds the
periods, the category tree with its weights, how scores combine, how a term
carries the previous one, and the scale. DepEd's orders and the college
preset are both schemes, worked out by the same calculator
(`computePeriodGrades`), and a test counts under a category id of its class's
scheme. The E-Class Record fill is offered only for DepEd schemes.

`lib/class_record/` finds the layout by reading the file (the "HIGHEST
POSSIBLE SCORE" row, the WW/PT/EX headers, and the learner rows), so the
Grades 2-10 three-term, Strengthened SHS, and DO 8 quarterly templates all
work. It edits only the cells it fills and asks Excel to recalculate on open.
`test/fixtures/ecr/` holds the real DepEd templates the tests run against.

## Design choices for older teachers

- **Atkinson Hyperlegible** typeface (Braille Institute), so I/l/1 and O/0
  never look alike.
- 20 pt body text and 64 px-tall buttons. Text-on-background contrast is 7:1
  or higher (WCAG AAA).
- Colour never carries meaning alone. Right, wrong, and "please check" each
  have their own icon.
- Respects the phone's text-size setting (up to 1.6×). Tests check that no
  screen overflows at 1.6× on a 360 px phone.
- One clear main action per screen, plain words, and a confirmation before
  anything is deleted.

## How the reading works

`lib/omr/` is plain Dart, and the same file (`sheet_layout.dart`) drives both
the printed PDF and the reader:

1. Shrink the photo and binarize it against each pixel's neighbourhood, so
   shadows and uneven light don't matter.
2. Find the four solid corner squares, then fit a perspective transform from
   page millimetres to photo pixels. An extra square next to the top-left
   corner tells which way up the page is, so sideways and upside-down photos
   still work.
3. Measure how much of the centre of each bubble is dark. One filled bubble
   counts as the answer. Blanks, double marks, and half-erased marks are
   flagged for the teacher instead of being guessed silently.

## Reading class lists from photos

Text recognition runs on the phone, offline, and the photo is never
uploaded: Google ML Kit on Android (`MainActivity.kt`, bundled model) and
Apple Vision on iOS (`AppDelegate.swift`), behind the
`egrado/text_recognition` channel. (The `google_mlkit_text_recognition`
plugin can't be used on iOS here: its Swift package needs an older
`gtm-session-fetcher` than Firebase does.)

`lib/domain/name_list.dart` turns the recognised lines into names. It
joins words on the same row, drops row numbers, scores and headings
("NAMES", "BOYS"), and reads lists printed in columns (boys | girls) one
column at a time.

## Architecture (MVVM + Provider + Drift)

```
lib/
├── domain/        Pure Dart models and rules (scoring, numbering students)
├── data/
│   ├── database/      Drift tables and AppDatabase (offline SQLite)
│   └── repositories/  Interfaces + Drift implementations, exposed as streams
├── services/      Device features: camera, sheet reader, printing, export
├── omr/ sheet/ export/   Answer-sheet reader, printable PDF, CSV builder
├── data/auth/     AuthRepository + Firebase implementation
├── ui/<feature>/  One folder per screen:
│   ├── *_view_model.dart   ChangeNotifier: state and commands, no widgets
│   └── *_view.dart         Widgets only: watches the ViewModel, navigates
└── app_providers.dart   Composition root: every repository and service
```

- **Model**: `domain/` plus repositories. Screens never touch the database
  directly.
- **ViewModel**: each extends `ui/core/view_model.dart`. It subscribes to
  repository streams, so screens update live when data changes. Saves return
  `true` or `false`, and the View shows a plain message when a save fails.
- **View**: each `…Page` creates its ViewModel with `ChangeNotifierProvider`
  and reads it with `context.watch`. Dialogs, navigation, and snackbars live
  in the View.
- **Database**: deleting a class cascades to its students, tests, and scores
  through foreign keys. A score is keyed by student number, so it survives
  the student being removed from the class list.

## Firebase setup (project `egrado-dddb4`)

Already done: the Android and iOS apps `com.maalam.egrado` are registered,
`lib/firebase_options.dart` and both platform config files are generated,
and this Mac's **debug** SHA-1 and SHA-256 fingerprints are added to the
Android app.

Google sign-in is set up: the Google and Email providers are on, the config
files include the Google OAuth clients, and iOS has the `REVERSED_CLIENT_ID`
URL scheme and `GIDClientID` in `ios/Runner/Info.plist`.

**Before releasing on Android**, add the release signing fingerprints in
Firebase → Project settings → the `com.maalam.egrado` Android app → Add
fingerprint:

- the upload keystore's SHA-1 and SHA-256 (`keytool -list -v -keystore
  <file> -alias upload`), and
- if you use Play App Signing, the **app signing key** SHA-1 and SHA-256
  from Play Console → Test and release → App integrity.

Then download `google-services.json` again, or re-run `flutterfire
configure`.

## Icons and splash

The source artwork is in `assets/icons/`. After changing it, regenerate:

```bash
fvm dart run flutter_launcher_icons
fvm dart run flutter_native_splash:create
```

The Android adaptive icon uses `assets/icons/launcher_foreground.png`,
sized to stay inside the circular mask.

## Development

The Firebase config files hold API keys and are not in the repo
(`lib/firebase_options.dart`, `android/app/google-services.json`,
`ios/Runner/GoogleService-Info.plist`). Create them once per machine:

```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=egrado-dddb4 --platforms=android,ios,web \
  --android-package-name=com.maalam.egrado --ios-bundle-id=com.maalam.egrado
```

Then:

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs   # after editing tables
fvm flutter test                                                # unit + widget
fvm flutter test integration_test -d <device-id>                # on a device
fvm flutter run
```

- Unit tests run the repositories and ViewModels against an in-memory SQLite
  database.
- Widget tests pump real screens on that database, with the camera, printer,
  and share sheet faked.
- The integration test runs on a device: it saves a class, closes the app,
  and checks that the class is still there when the app reopens.
- `test/fixtures/` holds simulated phone photos of sheets printed from the
  real PDF generator.

CI (`.github/workflows/ci.yml`) runs analyze, the tests, and a web build on
every pull request. It compiles against a placeholder
`lib/firebase_options.dart` (`.github/ci/`), so CI builds cannot sign in.

## Releasing

Raise the build number (the part after `+` in `pubspec.yaml`'s `version`)
for every store upload.

**Android (Google Play).** Create an upload keystore once and keep it backed
up outside the repo. Losing it means you can no longer update the app.

```bash
keytool -genkey -v -keystore ~/egrado-upload.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties` (gitignored):

```properties
storeFile=/Users/<you>/egrado-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without that file, release builds are signed with the debug key (Gradle
prints a warning), and Play rejects them. Add the upload key's and Play
App Signing key's fingerprints to Firebase (see *Firebase setup*), then:

```bash
fvm flutter build appbundle --obfuscate --split-debug-info=debug-info/ \
  --dart-define-from-file=config/release.json
```

**iOS (TestFlight).** `fvm flutter build ipa --dart-define-from-file=config/release.json`, then upload
`build/ios/ipa/*.ipa` with Transporter or Xcode. `Info.plist` declares no
non-exempt encryption, so uploads skip the export-compliance question.

**Web (Firebase Hosting).** `firebase.json` serves `build/web` as a
single-page app. `Cross-Origin-Opener-Policy: same-origin-allow-popups`
keeps the Google sign-in popup working. Add the hosting domain under
Firebase → Authentication → Settings → Authorized domains.

```bash
fvm flutter build web --release --dart-define-from-file=config/release.json
firebase deploy --only hosting,firestore   # also publishes firestore.rules
```

`/` is the landing page (`web/landing/`, markup in `web/index.html`) and never
starts Flutter; the teacher web app opens at `/app` (any other path works too).
`web/landing/route.js` decides which, and `web/flutter_bootstrap.js` only loads
Flutter for the app. When running locally, open `/app`. Landing prices come from
`web/landing/lib.js`: keep them in step with `docs/pricing.md`.

The privacy policy and account-deletion pages are in `web/legal/`. They're served at
`/legal/privacy.html` (linked from Account → *Privacy policy*) and
`/legal/delete-account.html` (Google Play asks for this one). The terms of use
are at `/legal/terms.html`, linked from the eGrado Pro screen.

**Feedback.** Account → *Send feedback* opens an email to the address
given at build time, with the app version already written in. Release
builds read it from `config/release.json` (`--dart-define-from-file`). Without it, the share
sheet opens instead.

**Crash reports.** Release builds on Android and iOS send crashes, and
errors the teacher only saw as a plain message, to Firebase Crashlytics
(`lib/services/error_reporter.dart`). Debug runs and the web only print.
For readable iOS stack traces, upload dSYMs: run `flutterfire configure`
once and say yes to the Crashlytics symbol-upload build phase. For
Android builds made with `--obfuscate`, upload the symbols:
`firebase crashlytics:symbols:upload --app=<android app id> debug-info/`.

**Database upgrades.** `drift_schemas/` holds a snapshot of every schema
version that left the repo, and `test/drift/` checks that upgrading from
each one gives the current tables. After raising `schemaVersion`:

```bash
fvm dart run drift_dev make-migrations
fvm flutter test test/drift
```

**Deleting an account** (Account → *Delete my account*) asks the teacher
to confirm who they are, stops sync, deletes their results links and
synced rows, then their profile, then this device's data, and finally
the sign-in (`lib/data/accounts/account_deletion.dart`). If it fails
partway, everything on the device is queued to upload again, so nothing
is lost. Deploy `firestore.rules` before releasing it: older rules
refuse the deletes.

## Accounts, roles and admin

Each account has a profile in Firestore (`users/{uid}`) holding its
**roles**. Roles map to permissions in one place
(`lib/domain/access_control.dart`), and `firestore.rules` enforces the same
mapping on the server. Keep the two in step.

| Role | Can |
|---|---|
| Teacher | Classes, tests, scanning and grades (every new account) |
| Admin | See all accounts, turn accounts off/on, give or remove roles and Pro, usage counts, results links |

Admins find **Admin → Accounts and roles** in the Account tab. No one can
change their own roles or turn themselves off, so the last admin can't lock
everyone out. A turned-off account can sign in but only sees a "turned off"
screen; nothing is deleted.

**First admin:** sign in once so the profile exists, then in the Firebase
console open Firestore → `users` → your uid and set `roles` to
`["teacher", "admin"]`. After that, admins grant roles from the app.

**Deploy the rules** after changing them:
`npx firebase-tools deploy --only firestore:rules`.

## Free and Pro

What each plan includes and the prices are in `docs/pricing.md`. A
teacher's Pro is `users/{uid}.proUntil` (a timestamp) and `proSource`
(`store`, `admin` or `web`), read by `lib/domain/plan.dart` and checked by
`firestore.rules`. `PlanAccess` (`lib/ui/core/plan_access.dart`) tells every
screen whether a class can be edited:

- **Free on a phone:** up to 3 classes. With more (after Pro ends), the
  teacher picks 3 to keep editing; the rest are view-only.
- **Free in the browser:** everything is view-only.
- **Pro:** everything.

**Giving Pro** (testers, school licenses): Account → Accounts and roles →
a teacher → Plan. Admins can't change their own Pro: set `proUntil` and
`proSource: "admin"` on your own `users` document in the Firebase console.

**Selling Pro (RevenueCat).** Purchases go through the App Store and Google
Play; RevenueCat checks them, and `functions/` copies the result onto the
account. The app never unlocks Pro by itself: it starts the purchase
(`lib/services/revenuecat_purchases.dart`) and waits for the account.

The eGrado Pro screen (`lib/ui/pro/`) is the paywall: it lists the plans in
RevenueCat's current offering at the store's prices, with the free trial when
the teacher can have one. Nothing needs designing in RevenueCat's Paywalls.
**Manage my purchase** opens RevenueCat's Customer Center, or the
store's own page if that isn't available.

To set it up:

1. In App Store Connect and the Play Console, create the products: a yearly
   and a monthly auto-renewing subscription. Prices and the free trial are
   in `docs/pricing.md`.
2. In RevenueCat, add both apps and the products `yearly` and
   `monthly`, for the Test Store too. Attach **every** product to an
   entitlement named `egrado_pro`; one left out takes money without
   unlocking Pro.
3. Make an offering the *current* one, with the packages *Annual* and
   *Monthly*. The app can also sell a *Lifetime* package, but eGrado doesn't
   offer one for now, so leave it out.
4. Review `web/legal/terms.html` and `web/legal/privacy.html`, then deploy
   the website: the Pro screen links to both. Give App Store Connect the
   terms too (App Information → License Agreement). Customer Center needs a
   RevenueCat Pro or Enterprise plan.
5. Put RevenueCat's public app keys in `config/release.json` as
   `REVENUECAT_APPLE_KEY` and `REVENUECAT_GOOGLE_KEY`. Without them release
   builds show no prices.
6. The functions need the Blaze (pay-as-you-go) plan. Set their secrets
   and deploy them:
   ```bash
   npx firebase-tools functions:secrets:set REVENUECAT_SECRET_KEY    # RevenueCat secret API key (v1)
   npx firebase-tools functions:secrets:set REVENUECAT_WEBHOOK_AUTH  # any long random string
   npx firebase-tools deploy --only functions
   ```
7. In RevenueCat → Integrations → Webhooks, point a webhook at the
   deployed `revenueCatWebhook` URL, with the same
   `REVENUECAT_WEBHOOK_AUTH` value as its Authorization header.

**Trying purchases.** Debug builds use RevenueCat's Test Store, which sells
for pretend money and needs no App Store or Play setup. Release builds never
do: RevenueCat closes a release build that has a Test Store key. The server
ignores pretend purchases, so to see Pro turn on, put
`ALLOW_TEST_STORE=true` in `functions/.env` and deploy; take it out and
deploy again before launch. To try the real stores' sandboxes from a debug
build, run it with `--dart-define-from-file=config/release.json
--dart-define=REVENUECAT_TEST_KEY=`.

Functions tests: `cd functions && npm install && npm test`.

## Trying it out

- `dart run tool/make_sample_sheets.dart` writes printable sample papers to
  `answer_sheets/samples/` (answer key, two pre-shaded student papers that
  scan as 17/20 and 14/20, and blank named sheets).
- In debug builds, signing in as `engpa@email.com` adds a matching sample
  class the first time (only if the account has no classes yet).
