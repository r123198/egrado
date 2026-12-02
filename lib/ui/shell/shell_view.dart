import 'package:egrado/ui/account/account_view.dart';
import 'package:egrado/ui/home/home_view.dart';
import 'package:egrado/ui/shell/shell_view_model.dart';
import 'package:egrado/ui/tests_tab/all_tests_view.dart';
import 'package:egrado/ui/theme/app_theme.dart';
import 'package:egrado/ui/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The signed-in app: Tests · Classes · Account. A bottom tab bar on a
/// phone; a side rail on a tablet or in the browser. Each tab keeps its own
/// history, so the tabs stay visible while moving around inside one.
class ShellPage extends StatelessWidget {
  const ShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShellViewModel(),
      child: const _ShellView(),
    );
  }
}

typedef _Destination = ({IconData icon, IconData selectedIcon, String label});

const List<_Destination> _destinations = [
  (
    icon: Icons.assignment_outlined,
    selectedIcon: Icons.assignment,
    label: 'Tests',
  ),
  (icon: Icons.groups_outlined, selectedIcon: Icons.groups, label: 'Classes'),
  (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Account'),
];

class _ShellView extends StatefulWidget {
  const _ShellView();

  @override
  State<_ShellView> createState() => _ShellViewState();
}

class _ShellViewState extends State<_ShellView> {
  final _navigators = {
    for (final tab in AppTab.values) tab: GlobalKey<NavigatorState>(),
  };

  static const _roots = {
    AppTab.tests: AllTestsPage(),
    AppTab.classes: ClassesPage(),
    AppTab.account: AccountPage(),
  };

  int _seenResets = 0;

  /// After the workspace was emptied, nothing open can still be shown.
  void _closeEverythingIfReset(ShellViewModel viewModel) {
    if (viewModel.resets == _seenResets) return;
    _seenResets = viewModel.resets;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final navigator in _navigators.values) {
        navigator.currentState?.popUntil((route) => route.isFirst);
      }
    });
  }

  void _select(ShellViewModel viewModel, int index) {
    final tab = AppTab.values[index];
    if (viewModel.select(tab)) {
      _navigators[tab]?.currentState?.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShellViewModel>();
    _closeEverythingIfReset(viewModel);
    final current = viewModel.tab;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.medium;

    // The navigators keep their GlobalKeys, so turning a tablet or resizing
    // a browser window moves them between layouts without losing history.
    // Their own messenger puts snack bars inside the tab's page, where they
    // move up out of the way of its floating button instead of covering it.
    final tabs = ScaffoldMessenger(
      child: IndexedStack(
        index: current.index,
        children: [
          for (final tab in AppTab.values)
            Navigator(
              key: _navigators[tab],
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => _roots[tab]!),
            ),
        ],
      ),
    );

    return NavigatorPopHandler<Object?>(
      onPopWithResult: (_) => _navigators[current]?.currentState?.maybePop(),
      child: Scaffold(
        body: wide
            ? Row(
                children: [
                  _SideRail(
                    selectedIndex: current.index,
                    onSelected: (i) => _select(viewModel, i),
                  ),
                  Expanded(child: tabs),
                ],
              )
            : tabs,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: current.index,
                onDestinationSelected: (i) => _select(viewModel, i),
                destinations: [
                  for (final d in _destinations)
                    NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: d.label,
                    ),
                ],
              ),
      ),
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: SafeArea(
        right: false,
        child: NavigationRail(
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelected,
          leading: const Padding(
            padding: EdgeInsets.only(top: Gap.m, bottom: Gap.l),
            child: BrandMark(size: 44, showName: false),
          ),
          destinations: [
            for (final d in _destinations)
              NavigationRailDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: Text(d.label),
                padding: const EdgeInsets.only(bottom: Gap.s),
              ),
          ],
        ),
      ),
    );
  }
}
