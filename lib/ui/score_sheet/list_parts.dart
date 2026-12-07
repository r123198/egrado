import 'dart:async';
import 'dart:math' as math;

import 'package:egrado/domain/graded_task.dart';
import 'package:egrado/domain/score_entry.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/layout.dart';
import 'package:flutter/material.dart';

/// Below this width a student's controls sit under their name.
const double _stackedBelow = 520;

/// The list layout's page: [top] across the full width, then the
/// [children] in the centred content column.
///
/// Every row is built up front (not lazily) so Next on the keyboard can
/// always reach the following student's field.
class SheetListPage extends StatelessWidget {
  const SheetListPage({super.key, required this.top, required this.children});

  final Widget top;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final side = math.max(
          pageGutter(width),
          (width - kContentMaxWidth) / 2,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: kFabClearance + Gap.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              Padding(
                padding: EdgeInsets.fromLTRB(side, Gap.s, side, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A row of choices that scrolls sideways: which activity, day or
/// criterion the list is showing.
///
/// With only one choice there is nothing to pick, so nothing shows.
class ChoiceStrip<T> extends StatelessWidget {
  const ChoiceStrip({
    super.key,
    required this.label,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  /// What is being picked: "Pick an activity".
  final String label;
  final List<T> values;
  final String Function(T value) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.inkMuted,
          ),
        ),
        const SizedBox(height: Gap.xs),
        _strip(),
      ],
    );
  }

  Widget _strip() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final v in values)
            Padding(
              padding: const EdgeInsets.only(right: Gap.xs),
              child: ChoiceChip(
                label: Text(labelOf(v)),
                selected: v == selected,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: v == selected ? Colors.white : AppColors.ink,
                ),
                onSelected: (_) => onSelected(v),
              ),
            ),
        ],
      ),
    );
  }
}

/// What the list is showing and how the class is doing on it, with a
/// button for its other actions.
class ListSummaryCard extends StatelessWidget {
  const ListSummaryCard({
    super.key,
    required this.title,
    required this.lines,
    this.actions = const [],
  });

  final String title;
  final List<String> lines;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: Gap.s),
      padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.s),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleLarge),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                line,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: Gap.s),
            Wrap(spacing: Gap.s, runSpacing: Gap.xs, children: actions),
          ],
        ],
      ),
    );
  }
}

/// One student in the list: number and name, a line about them, and the
/// controls for entering their mark. On a narrow screen the controls go
/// under the name.
class StudentEntryRow extends StatelessWidget {
  const StudentEntryRow({
    super.key,
    required this.number,
    required this.name,
    required this.controls,
    this.detail,
    this.detailColor = AppColors.inkMuted,
  });

  final int number;
  final String name;
  final String? detail;
  final Color detailColor;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final who = Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            '$number',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: TextStyle(fontSize: 14, color: detailColor),
                ),
            ],
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Gap.s),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _stackedBelow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                who,
                const SizedBox(height: Gap.xs),
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: controls,
                  ),
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: who),
              const SizedBox(width: Gap.s),
              controls,
            ],
          );
        },
      ),
    );
  }
}

/// A small labelled button, e.g. "Full" or "Excused", with a tooltip that
/// says whose mark it sets.
class QuickMarkButton extends StatelessWidget {
  const QuickMarkButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.onPressed,
    this.isSelected = false,
    this.color = AppColors.primary,
    this.fill = AppColors.primarySoft,
  });

  final String label;
  final String tooltip;
  final VoidCallback onPressed;
  final bool isSelected;
  final Color color;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: tooltip,
        excludeSemantics: true,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
            backgroundColor: isSelected ? fill : null,
            foregroundColor: isSelected ? color : AppColors.ink,
            side: BorderSide(
              color: isSelected ? color : AppColors.line,
              width: isSelected ? 2 : 1.5,
            ),
          ),
          // Shrinks rather than wraps when the button is narrow.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

/// A box to type one student's score in. It saves when Next is pressed
/// or the box loses focus, and says in plain words when a score can't be
/// used.
class MarkField extends StatefulWidget {
  const MarkField({
    super.key,
    required this.mark,
    required this.highestScore,
    required this.semanticLabel,
    required this.onSave,
    this.allowExcused = true,
  });

  final TaskMark? mark;
  final double highestScore;
  final String semanticLabel;
  final Future<bool> Function(TaskMark? mark) onSave;

  /// Ratings can't be excused.
  final bool allowExcused;

  @override
  State<MarkField> createState() => _MarkFieldState();
}

class _MarkFieldState extends State<MarkField> {
  late final _controller = TextEditingController(text: entryText(widget.mark));
  final _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
      // The "/ 50" comes and goes with the cursor (see build).
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(MarkField old) {
    super.didUpdateWidget(old);
    // Saved elsewhere (a Full button, the table): show it, unless the
    // teacher is typing here.
    if (old.mark != widget.mark && !_focus.hasFocus) {
      _controller.text = entryText(widget.mark);
      _error = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Saves what is typed if it changed. False when it can't be used.
  bool _commit() {
    final TaskMark? mark;
    switch (parseScoreEntry(_controller.text, widget.highestScore)) {
      case InvalidEntry(:final message):
        setState(() => _error = message);
        return false;
      case MarkEntry(mark: ExcusedMark()) when !widget.allowExcused:
        setState(() => _error = 'Type a rating, or leave it blank.');
        return false;
      case ClearEntry():
        mark = null;
      case MarkEntry(mark: final m):
        mark = m;
    }
    if (_error != null) setState(() => _error = null);
    if (mark != widget.mark) unawaited(_save(mark));
    return true;
  }

  Future<void> _save(TaskMark? mark) async {
    final saved = await widget.onSave(mark);
    if (!saved && mounted) {
      setState(() => _error = 'Not saved. Please try again.');
    }
  }

  void _onSubmitted(String _) {
    if (_commit()) {
      _focus.nextFocus();
    } else {
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return SizedBox(
      width: 112 * scale.clamp(1.0, 1.6),
      child: Semantics(
        label: widget.semanticLabel,
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          onSubmitted: _onSubmitted,
          // Moving on is decided in onSubmitted, after the score is checked.
          onEditingComplete: () {},
          decoration: InputDecoration(
            hintText: 'Score',
            hintStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.inkMuted,
            ),
            // While empty and not being typed in, the box just says
            // "Score"; the "/ 50" would squeeze it out.
            suffixText: _focus.hasFocus || _controller.text.isNotEmpty
                ? '/ ${formatScore(widget.highestScore)}'
                : null,
            errorText: _error,
            errorMaxLines: 3,
            isDense: true,
          ),
        ),
      ),
    );
  }
}
