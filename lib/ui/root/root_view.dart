import 'package:egrado/app_providers.dart';
import 'package:egrado/data/accounts/account_repository.dart';
import 'package:egrado/data/auth/auth_repository.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/links/results_link_repository.dart';
import 'package:egrado/data/sync/sync_models.dart';
import 'package:egrado/dev/sample_seeder.dart';
import 'package:egrado/dev/test_data_seeder.dart';
import 'package:egrado/domain/access_control.dart';
import 'package:egrado/services/purchase_service.dart';
import 'package:egrado/ui/auth/sign_in_view.dart';
import 'package:egrado/ui/root/account_disabled_view.dart';
import 'package:egrado/ui/root/root_view_model.dart';
import 'package:egrado/ui/root/web_needs_pro_view.dart';
import 'package:egrado/ui/setup_guide/setup_gate.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/brand_mark.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The base type is already large, so system text scaling is honoured up
/// to 1.6× — enough for low vision without breaking the layouts.
const double _maxTextScale = 1.6;

/// The whole app. Each stage (sign-in, signed in) gets a fresh
/// navigator; a signed-in teacher's data providers sit above it so every
/// screen can reach them.
class EgradoApp extends StatelessWidget {
  const EgradoApp({
    super.key,
    required this.auth,
    required this.accounts,
    this.openDatabase = AppDatabase.forUser,
    this.openSync = _noSync,
    this.openLinks = _noLinks,
    this.openPurchases = _noPurchases,
    this.onWeb = kIsWeb,
  });

  /// In the browser, where only Pro accounts (and admins) get the app.
  final bool onWeb;

  final AuthRepository auth;
  final AccountRepository accounts;
  final AppDatabase Function(String uid) openDatabase;

  /// Where a signed-in teacher's data is kept online; null keeps it on
  /// this device only (tests).
  final SyncRemote? Function(String uid) openSync;

  /// Where a signed-in teacher's results links are kept.
  final ResultsLinkRepository Function(String uid) openLinks;

  /// Where a signed-in teacher buys Pro.
  final PurchaseService Function(String uid) openPurchases;

  static SyncRemote? _noSync(String uid) => null;

  static ResultsLinkRepository _noLinks(String uid) => const NoResultsLinks();

  static PurchaseService _noPurchases(String uid) => const NoPurchases();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: auth),
        Provider<AccountRepository>.value(value: accounts),
        ChangeNotifierProvider(
          create: (_) => RootViewModel(auth, accounts, onWeb: onWeb),
        ),
      ],
      child: Builder(
        builder: (context) {
          final state = context.watch<RootViewModel>().state;
          final app = switch (state) {
            RootLoading() => _app(const _LaunchView(), 'loading'),
            RootSignedOut() => _app(const SignInPage(), 'signed-out'),
            RootAccountDisabled(:final user) => _app(
              AccountDisabledPage(
                email: user.email,
                onSignOut: context.read<RootViewModel>().signOut,
              ),
              'disabled-${user.uid}',
            ),
            RootWebNeedsPro(:final user) => _app(
              WebNeedsProPage(
                email: user.email,
                onSignOut: context.read<RootViewModel>().signOut,
              ),
              'web-needs-pro-${user.uid}',
            ),
            RootSignedIn(:final user, :final profile) =>
              Provider<AccountProfile>.value(
                value: profile,
                child: AppProviders(
                  key: ValueKey(user.uid),
                  database: openDatabase(user.uid),
                  syncRemote: openSync(user.uid),
                  links: openLinks(user.uid),
                  purchases: openPurchases(user.uid),
                  child: SampleSeeder(
                    email: user.email,
                    child: TestDataSeeder(
                      email: user.email,
                      child: _app(const SetupGate(), 'signed-in-${user.uid}'),
                    ),
                  ),
                ),
              ),
          };
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: app,
          );
        },
      ),
    );
  }

  static Widget _app(Widget home, String stage) => MaterialApp(
    key: ValueKey(stage),
    title: 'eGrado',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: child ?? const SizedBox.shrink(),
    ),
    home: home,
  );
}

/// Matches the native splash so the hand-over is seamless.
class _LaunchView extends StatelessWidget {
  const _LaunchView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: BrandMark(size: 96, showName: false)),
    );
  }
}
