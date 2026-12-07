import 'package:egrado/grading/grading_policy.dart';
import 'package:egrado/domain/class_identity.dart';
import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/data/repositories/class_record_repository.dart';
import 'package:egrado/data/repositories/class_repository.dart';
import 'package:egrado/data/repositories/workspace_repository.dart';
import 'package:egrado/domain/teaching_level.dart';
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

class _FailingWorkspace implements WorkspaceRepository {
  @override
  Stream<TeachingLevel?> watchLevel() => Stream.value(null);

  @override
  Future<void> setLevel(TeachingLevel level) async =>
      throw Exception('disk full');

  @override
  Future<void> resetTo(TeachingLevel level) async =>
      throw Exception('disk full');

  @override
  Stream<String?> watchSheetView() => Stream.value(null);

  @override
  Future<void> setSheetView(String view) async => throw Exception('disk full');
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('RootViewModel', () {
    test('first launch: loading, then the welcome tour', () async {
      final vm = RootViewModel(
        FakeAuthRepository(),
        FakeOnboardingRepository(),
        FakeAccountRepository(),
      );
      expect(vm.state, isA<RootLoading>());
      await _settle();
      expect(vm.state, isA<RootOnboarding>());
      await vm.finishOnboarding();
      expect(vm.state, isA<RootSignedOut>());
      vm.dispose();
    });

    test('a returning signed-in teacher goes straight to the app', () async {
      final vm = RootViewModel(
        FakeAuthRepository(signedIn: teacher),
        FakeOnboardingRepository(),
        FakeAccountRepository(),
      );
      await _settle();
      expect((vm.state as RootSignedIn).user.uid, teacher.uid);
      vm.dispose();
    });

    test('signing in and out moves between screens', () async {
      final auth = FakeAuthRepository();
      final vm = RootViewModel(
        auth,
        FakeOnboardingRepository(complete: true),
        FakeAccountRepository(),
      );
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

    test('finishing the tour is remembered', () async {
      final store = FakeOnboardingRepository();
      final vm = RootViewModel(
        FakeAuthRepository(),
        store,
        FakeAccountRepository(),
      );
      await _settle();
      await vm.finishOnboarding();
      expect(store.complete, isTrue);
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

  group('switching between DepEd and college', () {
    late AppDatabase db;
    late DriftWorkspaceRepository workspace;
    late DriftClassRepository classes;

    setUp(() {
      db = memoryDatabase();
      workspace = DriftWorkspaceRepository(db);
      classes = DriftClassRepository(db);
    });
    tearDown(() => db.close());

    AccountViewModel make() => AccountViewModel(
      FakeAuthRepository(signedIn: teacher),
      workspace: workspace,
      classes: classes,
    );

    test('an empty workspace just takes the new level', () async {
      final vm = make();
      await _settle();
      expect(vm.level, isNull);
      expect(vm.hasData, isFalse);
      expect(await vm.switchTo(TeachingLevel.college), isTrue);
      await _settle();
      expect(vm.level, TeachingLevel.college);
      vm.dispose();
    });

    test('switching deletes everything and starts fresh', () async {
      await seedSchool(
        db,
        results: [
          testResult(1, [0, 1, 2, 3, 0]),
        ],
      );
      await DriftClassRecordRepository(db)
          .saveFill('c1', names: {1: 'DELA CRUZ, JUAN'}, placements: {});
      final vm = make();
      await _settle();
      // Classes from before the question: DepEd.
      expect(vm.level, TeachingLevel.depEd);
      expect(vm.dataSummary, '1 class, 3 students and 1 test');

      expect(await vm.switchTo(TeachingLevel.college), isTrue);
      await _settle();
      expect(vm.level, TeachingLevel.college);
      expect(vm.hasData, isFalse);
      for (final table in [
        'school_classes',
        'students',
        'exams',
        'exam_results',
        'record_names',
        'record_placements',
      ]) {
        final row = await db
            .customSelect('SELECT COUNT(*) AS n FROM $table')
            .getSingle();
        expect(row.read<int>('n'), 0, reason: table);
      }
      vm.dispose();
    });

    test('choosing the level you already have deletes nothing', () async {
      await seedSchool(db);
      final vm = make();
      await _settle();
      expect(await vm.switchTo(TeachingLevel.depEd), isTrue);
      await _settle();
      expect(vm.hasData, isTrue);
      expect(await workspace.watchLevel().first, TeachingLevel.depEd);
      vm.dispose();
    });

    test('a failed reset deletes nothing', () async {
      await seedSchool(db);
      final vm = AccountViewModel(
        FakeAuthRepository(signedIn: teacher),
        workspace: _FailingWorkspace(),
        classes: classes,
      );
      await _settle();
      expect(await vm.switchTo(TeachingLevel.college), isFalse);
      expect(await classes.watchOverviews().first, hasLength(1));
      vm.dispose();
    });

    test('the reset is all or nothing', () async {
      await seedSchool(
        db,
        results: [
          testResult(1, [0, 1, 2, 3, 0]),
        ],
      );
      // Make the last step fail: the earlier deletes must roll back.
      await db.customStatement(
        "CREATE TRIGGER no_settings BEFORE INSERT ON settings "
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      );
      await expectLater(
        workspace.resetTo(TeachingLevel.college),
        throwsA(anything),
      );
      expect(await classes.watchOverviews().first, hasLength(1));
      final scores = await db
          .customSelect('SELECT COUNT(*) AS n FROM exam_results')
          .getSingle();
      expect(scores.read<int>('n'), 1);
    });
  });

  test(
    'new classes follow the workspace: college ones are ready to grade',
    () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final classes = DriftClassRepository(db);
      final vm = HomeViewModel(classes, DriftWorkspaceRepository(db));
      await _settle();
      expect(vm.needsLevel, isTrue);

      final collegeId = await vm.addClass(
        const ClassIdentity.college(subject: 'NCM 107', block: 'BSN 2G'),
        chosenLevel: TeachingLevel.college,
      );
      await _settle();
      expect(vm.needsLevel, isFalse);
      expect(vm.level, TeachingLevel.college);
      final college = await classes.watchClass(collegeId!).first;
      expect(college?.hasGradingSetup, isTrue);
      expect(college?.scheme.periodNames.first, 'Prelim');

      await DriftWorkspaceRepository(db).setLevel(TeachingLevel.depEd);
      await _settle();
      final depEdId = await vm.addClass(
        const ClassIdentity.depEd(
          gradeLevel: GradeLevel.grade7,
          section: 'Sampaguita',
          subject: 'Mathematics',
        ),
      );
      final depEd = await classes.watchClass(depEdId!).first;
      expect(depEd?.customScheme, isNull);
      expect(depEd?.scheme.isDepEd, isTrue);
      // Grade 7 Mathematics: DO 015's core weights, nothing left to pick.
      expect(depEd?.gradingPolicyId, do015Sy2026.id);
      expect(depEd?.subjectGroupId, 'core');

      final grade12Id = await vm.addClass(
        const ClassIdentity.depEd(
          gradeLevel: GradeLevel.grade12,
          section: 'Einstein',
          subject: 'General Chemistry 2',
        ),
      );
      final grade12 = await classes.watchClass(grade12Id!).first;
      expect(grade12?.gradingPolicyId, grade12Sy2026.id);
      // SHS weights depend on the strand: the teacher picks them.
      expect(grade12?.hasGradingSetup, isFalse);
      vm.dispose();
    },
  );

  test('starting over shows the Classes tab and closes open screens', () {
    final vm = ShellViewModel()..select(AppTab.account);
    expect(vm.resets, 0);
    vm.startOver();
    expect(vm.tab, AppTab.classes);
    expect(vm.resets, 1);
    vm.dispose();
  });

  test('tapping the current tab asks to go back to its top', () {
    final vm = ShellViewModel();
    expect(vm.select(AppTab.classes), isFalse);
    expect(vm.select(AppTab.classes), isTrue);
    vm.dispose();
  });
}
