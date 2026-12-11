import 'dart:async';

import 'package:egrado/data/database/app_database.dart';
import 'package:egrado/dev/test_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// The account to change, given when launching so no email is kept here.
const _email = String.fromEnvironment('TEST_DATA_EMAIL');

/// "add", "scan" (adds the class for trying the scanner) or "remove".
const _action = String.fromEnvironment('TEST_DATA');

/// In debug builds launched with `--dart-define=TEST_DATA=add` (or
/// `remove`) and `--dart-define=TEST_DATA_EMAIL=…`, adds or removes the
/// [TestData] of that one account. Otherwise does nothing.
class TestDataSeeder extends StatefulWidget {
  const TestDataSeeder({super.key, required this.email, required this.child});

  final String? email;
  final Widget child;

  @override
  State<TestDataSeeder> createState() => _TestDataSeederState();
}

class _TestDataSeederState extends State<TestDataSeeder> {
  @override
  void initState() {
    super.initState();
    if (!kDebugMode || _email.isEmpty || _action.isEmpty) return;
    if (widget.email?.trim().toLowerCase() != _email.toLowerCase()) {
      debugPrint('eGrado test data: another account is signed in.');
      return;
    }
    unawaited(_run(TestData(context.read<AppDatabase>())));
  }

  Future<void> _run(TestData data) async {
    try {
      final done = switch (_action) {
        'add' => await data.add(),
        'scan' => await data.addScanClass(),
        'remove' => await data.remove(),
        _ => false,
      };
      debugPrint('eGrado test data: $_action ${done ? 'done' : 'not needed'}.');
    } on Exception catch (e) {
      debugPrint('eGrado test data: $_action failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
