import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// Widest a step grows, so one question stays easy to read in a browser.
const double _stepMaxWidth = 560;

/// One screen of the guide: an icon, a question, and its button. The
/// button sits in the body, so the keyboard never covers it.
class SetupStepPage extends StatelessWidget {
  const SetupStepPage({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.child,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// What the step asks for, under the question.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: PageList(
            maxWidth: _stepMaxWidth,
            top: Gap.m,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Icon(icon, size: 56, color: AppColors.primary),
              ),
              const SizedBox(height: Gap.m),
              Semantics(
                header: true,
                child: Text(title, style: text.headlineMedium),
              ),
              const SizedBox(height: Gap.s),
              Text(
                detail,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
              if (child case final child?) ...[
                const SizedBox(height: Gap.l),
                child,
              ],
            ],
          ),
        ),
        PinnedFooter(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _stepMaxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
                  if (secondaryLabel case final label?)
                    TextButton(onPressed: onSecondary, child: Text(label)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Back, "Step 2 of 4" with a progress bar, and the way out.
class SetupHeader extends StatelessWidget {
  const SetupHeader({
    super.key,
    required this.number,
    required this.count,
    required this.onBack,
    required this.onLeave,
  });

  final int number;
  final int count;
  final VoidCallback onBack;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
            Expanded(
              child: Text(
                'Step $number of $count',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkMuted,
                ),
              ),
            ),
            Flexible(
              child: TextButton(
                onPressed: onLeave,
                child: const Text('Set up later'),
              ),
            ),
          ],
        ),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: number / count,
            minHeight: 6,
            color: AppColors.primary,
            backgroundColor: AppColors.line,
          ),
        ),
      ],
    );
  }
}

/// A step's single text box.
class SetupField extends StatefulWidget {
  const SetupField({
    super.key,
    required this.label,
    required this.hint,
    required this.initial,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String label;
  final String hint;
  final String initial;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<SetupField> createState() => _SetupFieldState();
}

class _SetupFieldState extends State<SetupField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    autofocus: true,
    style: const TextStyle(fontSize: 22),
    textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(labelText: widget.label, hintText: widget.hint),
    onChanged: widget.onChanged,
    onSubmitted: (_) => widget.onSubmitted(),
  );
}
