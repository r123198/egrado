import 'dart:math' as math;

import 'package:egrado/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Side margin of a page: snug on a phone, roomier from tablet width up.
double pageGutter(double width) => width >= Breakpoints.medium ? Gap.l : Gap.m;

/// Room left under a list so a floating button never hides the last row.
const double kFabClearance = kTouchHeight + Gap.xl;

/// A screen's scrolling content: one centred column that never grows past
/// [kContentMaxWidth], with the gutter for the window size.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required List<Widget> this.children,
    this.clearFab = false,
    this.top = 0,
    this.maxWidth = kContentMaxWidth,
  }) : itemCount = null,
       itemBuilder = null;

  /// Builds rows on demand; for long lists such as an answer key.
  const PageList.builder({
    super.key,
    required int this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.clearFab = false,
    this.top = 0,
    this.maxWidth = kContentMaxWidth,
  }) : children = null;

  final List<Widget>? children;
  final int? itemCount;
  final IndexedWidgetBuilder? itemBuilder;

  /// Leaves room at the end for a floating action button.
  final bool clearFab;
  final double top;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final side = math.max(pageGutter(width), (width - maxWidth) / 2);
        final padding = EdgeInsets.fromLTRB(
          side,
          top,
          side,
          clearFab ? kFabClearance + Gap.m : Gap.xl,
        );
        final children = this.children;
        if (children != null) {
          return ListView(padding: padding, children: children);
        }
        return ListView.builder(
          padding: padding,
          itemCount: itemCount,
          itemBuilder: itemBuilder!,
        );
      },
    );
  }
}

/// Buttons pinned to the bottom of a screen (Save, Add…), lined up with the
/// content column above instead of stretching across a wide window.
class PinnedFooter extends StatelessWidget {
  const PinnedFooter({super.key, required this.child, this.divider = false});

  final Widget child;

  /// A top edge, for footers that sit over scrolling content.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final footer = SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: pageGutter(MediaQuery.sizeOf(context).width),
              vertical: Gap.s,
            ),
            child: child,
          ),
        ),
      ),
    );
    if (!divider) return footer;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: footer,
    );
  }
}

/// Puts a screen's floating action button at the right edge of the content
/// column, so on a wide window it stays next to the list it acts on.
class _ContentEndFloat extends FloatingActionButtonLocation {
  const _ContentEndFloat();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final base = FloatingActionButtonLocation.endFloat.getOffset(geometry);
    final width = geometry.scaffoldSize.width;
    final side = math.max(pageGutter(width), (width - kContentMaxWidth) / 2);
    final contentEnd = width - side - geometry.floatingActionButtonSize.width;
    return Offset(math.min(base.dx, contentEnd), base.dy);
  }
}

const FloatingActionButtonLocation kContentFabLocation = _ContentEndFloat();

/// Rows that belong together in one white panel, split by thin lines.
/// Lighter than a separate card per row.
class ListGroup extends StatelessWidget {
  const ListGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One row of a [ListGroup]: optional badge or icon, a title, an optional
/// muted line under it, and whatever sits at the end.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.status,
    this.leading,
    this.trailing,
    this.onTap,
    this.chevron = false,
    this.muted = false,
  });

  final String title;
  final String? subtitle;

  /// An extra line under the subtitle, such as a coloured warning.
  final Widget? status;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Shows that tapping opens another screen.
  final bool chevron;

  /// Greys the title, for rows that are waiting on something.
  final bool muted;

  /// Most of a row the end slot may take; past that a score shrinks rather
  /// than squeezing the name (large text on a small phone).
  static const double _trailingShare = 0.4;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final leading = this.leading;
    final trailing = this.trailing;
    final subtitle = this.subtitle;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kTouchHeight + Gap.s),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.m,
            vertical: Gap.s,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                if (leading != null) ...[leading, const SizedBox(width: Gap.m)],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.titleMedium?.copyWith(
                          color: muted ? AppColors.inkMuted : AppColors.ink,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ?status,
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: Gap.s),
                  // Gives way to the title at large text sizes on a phone,
                  // shrinking a score instead of pushing it off the edge.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * _trailingShare,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: trailing,
                    ),
                  ),
                ],
                if (chevron)
                  const Padding(
                    padding: EdgeInsets.only(left: Gap.xs),
                    child: Icon(
                      Icons.chevron_right,
                      size: 30,
                      color: AppColors.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A short coloured line with an icon, for a row's state ("Answer key not
/// finished"), so meaning never rests on colour alone.
class StatusLine extends StatelessWidget {
  const StatusLine({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: Gap.xs),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The ⋮ menu in an app bar: rarer actions live here so the screen itself
/// shows only what's used every day.
class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key, required this.items});

  final List<MoreMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: 'More',
      icon: const Icon(Icons.more_vert),
      // Material caps menus at 280 wide, too narrow for large text.
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 360),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        for (final item in items)
          PopupMenuItem(
            value: item.onTap,
            height: kTouchHeight,
            child: Row(
              children: [
                Icon(
                  item.icon,
                  color: item.destructive ? AppColors.wrong : AppColors.ink,
                ),
                const SizedBox(width: Gap.s),
                Flexible(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 20,
                      color: item.destructive ? AppColors.wrong : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class MoreMenuItem {
  const MoreMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
}

/// A screen's one main action ("New test", "Add a class"), floating at the
/// end of the content column. Several tabs each have one at once, so none
/// takes part in page-transition hero animations.
class MainActionButton extends StatelessWidget {
  const MainActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: null,
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

/// An app bar whose title and ⋮ menu line up with the content column
/// below, instead of drifting to the window's edges on a tablet or in a
/// browser. On a phone it is an ordinary app bar.
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({super.key, this.title, this.actions, this.bottom});

  final Widget? title;
  final List<Widget>? actions;

  /// Tabs under the title, if any.
  final PreferredSizeWidget? bottom;

  /// Matches the theme's toolbar height.
  static const double _height = 72;

  /// Back button width plus the space Material leaves after it.
  static const double _backButtonSpan =
      kToolbarHeight + NavigationToolbar.kMiddleSpacing;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = pageGutter(width);
        // Where the content column starts (see PageList).
        final side = math.max(gutter, (width - kContentMaxWidth) / 2);
        // With a back button, it hangs just left of the column so the
        // title still starts where the content does.
        final left = canPop
            ? math.max(0.0, side - _backButtonSpan)
            : side - gutter;
        return Padding(
          padding: EdgeInsets.only(left: left, right: side - gutter),
          child: AppBar(
            title: title,
            actions: actions,
            bottom: bottom,
            titleSpacing: canPop ? NavigationToolbar.kMiddleSpacing : gutter,
          ),
        );
      },
    );
  }
}
