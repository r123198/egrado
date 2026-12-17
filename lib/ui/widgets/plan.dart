import 'package:egrado/domain/plan.dart';
import 'package:egrado/ui/core/plan_access.dart';
import 'package:egrado/ui/pro/pro_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The signed-in teacher's plan. [listen] rebuilds the caller when it
/// changes.
PlanAccess planOf(BuildContext context, {bool listen = true}) =>
    listen ? context.watch<PlanAccess>() : context.read<PlanAccess>();

/// Whether the signed-in account has Pro right now.
bool hasProNow(BuildContext context, {bool listen = true}) =>
    planOf(context, listen: listen).hasPro;

/// Whether [classId] can be changed on the teacher's plan.
bool canEditClass(BuildContext context, String classId, {bool listen = true}) =>
    planOf(context, listen: listen).canEdit(classId);

/// "Free plan · 2 of 3 classes", shown on free accounts.
String freeClassesLabel(int classCount) =>
    'Free plan · $classCount of $kFreeClassLimit classes';

/// A message with an OK button and, when [offerPro], one that opens the
/// Pro screen.
Future<void> _explain(
  BuildContext context, {
  required String title,
  required String message,
  bool offerPro = true,
}) async {
  final seePro = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
      actions: [
        if (offerPro)
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(context, offerPro),
          child: Text(offerPro ? 'See eGrado Pro' : 'OK'),
        ),
      ],
    ),
  );
  if (seePro == true && context.mounted) await openProPage(context);
}

/// Explains why no more classes can be added.
Future<void> showClassLimitDialog(BuildContext context) {
  if (planOf(context, listen: false).onWeb) {
    return _explain(
      context,
      title: 'Adding classes in the browser is part of Pro',
      message:
          'On the free plan, add classes in the eGrado app on your phone. '
          'eGrado Pro lets you do everything in the browser too.',
    );
  }
  return _explain(
    context,
    title: 'The free plan has $kFreeClassLimit classes',
    message:
        'You already have $kFreeClassLimit classes. eGrado Pro lets you add '
        'as many as you need. Or delete a class you no longer use to make '
        'room.',
  );
}

/// Explains why something in a view-only class can't be changed.
Future<void> showViewOnlyDialog(BuildContext context) => _explain(
  context,
  title: 'This class is view-only',
  message: _viewOnlyReason(planOf(context, listen: false)),
);

/// Explains a feature that is part of Pro.
Future<void> showProOnlyDialog(
  BuildContext context, {
  required String feature,
}) => _explain(
  context,
  title: '$feature is part of eGrado Pro',
  message:
      'Everything you have saved stays as it is, and the rest of eGrado '
      'stays free.',
);

String _viewOnlyReason(PlanAccess plan) => plan.onWeb
    ? 'Editing in the browser is part of eGrado Pro. You can still look at '
          'everything here, and edit it in the eGrado app on your phone.'
    : 'On the free plan you can edit $kFreeClassLimit classes; eGrado Pro '
          'edits them all. You can still look at this one, export its '
          'scores, or delete it.';

/// Shown where a Pro-only action would be, so the teacher knows why it
/// isn't there.
class ProOnlyNotice extends StatelessWidget {
  const ProOnlyNotice(this.text, {super.key, this.offerPro = false});

  final String text;

  /// Adds a button under the note that opens the Pro screen.
  final bool offerPro;

  @override
  Widget build(BuildContext context) {
    final note = NoticeBanner(
      icon: Icons.workspace_premium_outlined,
      text: text,
      color: AppColors.primary,
      background: AppColors.primarySoft,
    );
    if (!offerPro) return note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        note,
        const SizedBox(height: Gap.s),
        OutlinedButton.icon(
          icon: const Icon(Icons.workspace_premium_outlined),
          label: const Text('See eGrado Pro'),
          onPressed: () => openProPage(context),
        ),
      ],
    );
  }
}

/// Says a class is view-only and why, with the way to change which classes
/// can be edited. Nothing when [classId] can be edited.
class ViewOnlyBanner extends StatelessWidget {
  const ViewOnlyBanner(this.classId, {super.key});

  final String classId;

  @override
  Widget build(BuildContext context) {
    final plan = planOf(context);
    if (plan.canEdit(classId)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProOnlyNotice(
            'View-only. ${_viewOnlyReason(plan)}',
            offerPro: plan.onWeb,
          ),
          if (!plan.onWeb) ...[
            const SizedBox(height: Gap.s),
            OutlinedButton.icon(
              icon: const Icon(Icons.checklist),
              label: const Text('Choose classes to edit'),
              onPressed: () => openKeepClasses(context),
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens the screen where a free teacher picks the classes to keep
/// editing.
Future<void> openKeepClasses(BuildContext context) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: planOf(context, listen: false),
          child: const KeepClassesPage(),
        ),
      ),
    );

/// Pick up to [kFreeClassLimit] classes to keep editing on the free plan.
class KeepClassesPage extends StatefulWidget {
  const KeepClassesPage({super.key});

  @override
  State<KeepClassesPage> createState() => _KeepClassesPageState();
}

class _KeepClassesPageState extends State<KeepClassesPage> {
  late Set<String> _picked = planOf(context, listen: false).kept;
  bool _saving = false;

  void _toggle(String id, bool on) => setState(() {
    _picked = on ? {..._picked, id} : ({..._picked}..remove(id));
  });

  Future<void> _save() async {
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final ok = await planOf(context, listen: false).keep(_picked);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      navigator.pop();
    } else {
      showMessage(context, 'That could not be saved. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = planOf(context);
    final full = _picked.length >= kFreeClassLimit;
    final muted = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(color: AppColors.inkMuted);
    return Scaffold(
      appBar: AppBar(title: const Text('Classes to edit')),
      // Always in view, however many classes there are.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gap.m),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text('Save · ${_picked.length} of $kFreeClassLimit'),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Gap.m),
          children: [
            Text(
              'On the free plan you can edit $kFreeClassLimit classes. The '
              'others stay view-only: nothing in them is deleted.',
              style: muted,
            ),
            const SizedBox(height: Gap.s),
            Text(
              '${_picked.length} of $kFreeClassLimit chosen',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Gap.s),
            for (final c in plan.classes)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.name),
                subtitle: Text(
                  '${c.studentCount} students  ·  ${c.testCount} tests',
                ),
                value: _picked.contains(c.id),
                onChanged: _saving || (full && !_picked.contains(c.id))
                    ? null
                    : (on) => _toggle(c.id, on ?? false),
              ),
          ],
        ),
      ),
    );
  }
}
