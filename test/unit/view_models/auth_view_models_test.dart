import 'package:egrado/grading/scheme_presets.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/domain/plan.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/ui/home/home_view_model.dart';
import 'package:egrado/domain/app_user.dart';
import 'package:egrado/ui/account/account_view_model.dart';
import 'package:egrado/ui/auth/sign_in_view_model.dart';
import 'package:egrado/ui/onboarding/onboarding_view_model.dart';
import 'package:egrado/ui/root/root_view_model.dart';
import 'package:egrado/ui/shell/shell_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_accounts.dart';
import '../../support/fake_auth.dart';
import '../../support/fixtures.dart';
import '../../support/seed.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('RootViewModel', () {
    test('loading, then sign-in', () async {
      final vm = RootViewModel(FakeAuthRepository(), FakeAccountRepository());
      expect(vm.state, isA<RootLoading>());
      await _settle();
      expect(vm.state, isA<RootSignedOut>());
      vm.dispose();
    });

    test('a returning signed-in teacher goes straight to the app', () async {
      final vm = RootViewModel(
        FakeAuthRepository(signedIn: teacher),
        FakeAccountRepository(),
      );
      await _settle();
      expect((vm.state as RootSignedIn).user.uid, teacher.uid);
      vm.dispose();
    });

    test('signing in and out moves between screens', () async {
      final auth = FakeAuthRepository();
      final vm = RootViewModel(auth, FakeAccountRepository());
      await _settle();
      expect(vm.state, isA<RootSignedOut>());
      await auth.signInWithGoogle();
      await _settle();
      expect(vm.state, isA<RootSignedIn>());
      await auth.signOut();
      await _settle();
      expect(vm.state, isA<RootSignedOut>());
      vm.dispose();
    });
  });

  group('SignInViewModel', () {
    late FakeAuthRepository auth;
    late SignInViewModel vm;

    setUp(() {
      auth = FakeAuthRepository();
      vm = SignInViewModel(auth);
    });
    tearDown(() => vm.dispose());

    test('opens on Create account for the landing page sign-up link', () {
      expect(
        signInModeFor(Uri.parse('https://egrado.app/app/signup')),
        SignInMode.createAccount,
      );
      for (final url in ['/app', '/', '/app/signin', '/signup-x']) {
        expect(
          signInModeFor(Uri.parse('https://egrado.app$url')),
          SignInMode.signIn,
        );
      }
      final creating = SignInViewModel(
        auth,
        initialMode: SignInMode.createAccount,
      );
      expect(creating.isCreating, isTrue);
      creating.dispose();
      expect(vm.isCreating, isFalse);
    });

    test('checks the fields before trying to sign in', () async {
      await vm.submit();
      expect(vm.emailError, isNotNull);
      expect(vm.passwordError, isNotNull);
      expect(auth.currentUser, isNull);
    });

    test('signs in with a correct email and password', () async {
      vm
        ..setEmail(' ana@school.ph ')
        ..setPassword('secret1');
      await vm.submit();
      expect(vm.error, isNull);
      expect(auth.currentUser?.email, 'ana@school.ph');
    });

    test('shows the plain-language reason when sign-in fails', () async {
      vm
        ..setEmail('ana@school.ph')
        ..setPassword('wrong-pw');
      await vm.submit();
      expect(vm.error, 'The email or password is not correct.');
      expect(vm.isBusy, isFalse);
    });

    test('creating an account also needs a name', () async {
      vm
        ..toggleMode()
        ..setEmail('ana@school.ph')
        ..setPassword('secret1');
      await vm.submit();
      expect(vm.nameError, isNotNull);
      vm.setName('Ana Reyes');
      await vm.submit();
      expect(auth.currentUser?.displayName, 'Ana Reyes');
    });

    test('closing the Google window is not an error', () async {
      auth.googleCancels = true;
      await vm.signInWithGoogle();
      expect(vm.error, isNull);
      expect(auth.currentUser, isNull);
    });

    test('password reset asks for the email first', () async {
      await vm.sendPasswordReset();
      expect(vm.error, contains('email'));
      vm.setEmail('ana@school.ph');
      await vm.sendPasswordReset();
      expect(auth.lastResetEmail, 'ana@school.ph');
      expect(vm.info, contains('ana@school.ph'));
    });
  });

  test('onboarding steps forward and knows the last page', () {
    final vm = OnboardingViewModel();
    expect(vm.isLast, isFalse);
    vm.goTo(OnboardingViewModel.steps.length - 1);
    expect(vm.isLast, isTrue);
    vm
      ..goTo(99)
      ..dispose();
  });

  group('AccountViewModel', () {
    test('initials come from the name, else the email', () async {
      final vm = AccountViewModel(FakeAuthRepository(signedIn: teacher));
      await _settle();
      expect(vm.initials, 'MC');
      vm.dispose();

      final emailOnly = AccountViewModel(
        FakeAuthRepository(
          signedIn: const AppUser(uid: 'x', email: 'ben@x.ph'),
        ),
      );
      await _settle();
      expect(emailOnly.initials, 'B');
      emailOnly.dispose();
    });

    test('signs out', () async {
      final auth = FakeAuthRepository(signedIn: teacher);
      final vm = AccountViewModel(auth);
      expect(await vm.signOut(), isTrue);
      expect(auth.currentUser, isNull);
      vm.dispose();
    });
  });

  test('clearing the workspace deletes everything', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await seedSchool(
      db,
      results: [
        testResult(1, [0, 1, 2, 3, 0]),
      ],
    );
    final workspace = DriftWorkspaceRepository(db);
    await workspace.setGuideDone();
    await workspace.clear();
    for (final table in [
      'school_classes',
      'students',
      'exams',
      'exam_results',
      'settings',
    ]) {
      final row = await db
          .customSelect('SELECT COUNT(*) AS n FROM $table')
          .getSingle();
      expect(row.read<int>('n'), 0, reason: table);
    }
  });

  test('a new class can be graded at once, whatever the school', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final classes = DriftClassRepository(db);
    final vm = HomeViewModel(classes);
    addTearDown(vm.dispose);
    final id = await vm.addClass(
      const ClassIdentity(subject: 'Mathematics', section: 'Sampaguita'),
      plan: const PlanState.free(),
    );
    final c = await classes.watchClass(id!).first;
    expect(c?.name, 'Mathematics · Sampaguita');
    expect(c?.hasGradingSetup, isTrue);
    expect(c?.scheme.id, defaultScheme.id);
    expect(c?.scheme.isDepEd, isFalse);
    expect(c?.scheme.scale.mark(75), '3.00');
    expect(c?.scheme.scale.mark(74), '5.00');
  });

  test('tapping the current tab asks to go back to its top', () {
    final vm = ShellViewModel();
    expect(vm.select(AppTab.classes), isFalse);
    expect(vm.select(AppTab.classes), isTrue);
    vm.dispose();
  });
}
