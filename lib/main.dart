import 'dart:async';

import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/data/auth/firebase_auth_repository.dart';
import 'package:egrado/data/links/firestore_results_links.dart';
import 'package:egrado/data/sync/firestore_sync_remote.dart';
import 'package:egrado/firebase_options.dart';
import 'package:egrado/services/error_reporter.dart';
import 'package:egrado/ui/root/root_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:egrado/services/revenuecat_purchases.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _setUpCrashReports();
  runApp(
    EgradoApp(
      auth: FirebaseAuthRepository(),
      accounts: FirestoreAccountRepository(),
      openSync: FirestoreSyncRemote.new,
      openLinks: FirestoreResultsLinks.new,
      openPurchases: RevenueCatPurchases.forUser,
    ),
  );
}

/// Crashes and reported errors go to Firebase Crashlytics from release
/// builds on phones and tablets. Crashlytics has no web version; debug
/// runs only print, so testing doesn't fill the dashboard.
Future<void> _setUpCrashReports() async {
  if (kIsWeb) return;
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  if (kDebugMode) return;

  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crashlytics.recordError(error, stack, fatal: true));
    return true;
  };
  ErrorReporter.sink = (error, stack, {required reason}) =>
      unawaited(crashlytics.recordError(error, stack, reason: reason));
}
