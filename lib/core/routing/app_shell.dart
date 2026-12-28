import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../feature/app_feature.dart';
import '../ui/context_extensions.dart';
import '../ui/scale.dart';
import '../widgets/connection_banner.dart';

/// The main navigation. Every tab keeps its own pages and its scroll position.
RouteBase appShellRoute(List<AppTab> tabs) => StatefulShellRoute(
  builder: (_, _, shell) => AppShell(tabs: tabs, shell: shell),
  navigatorContainerBuilder: (_, shell, pages) => IndexedStack(
    index: shell.currentIndex,
    children: [
      for (final (index, page) in pages.indexed)
        _TabPages(isActive: index == shell.currentIndex, child: page),
    ],
  ),
  branches: [
    for (final tab in tabs)
      StatefulShellBranch(
        routes: [
          GoRoute(path: tab.path, builder: tab.builder, routes: tab.routes),
        ],
      ),
  ],
);

/// The pages of one tab. While another tab is visible they rest: no animation
/// runs, and nothing flies from them to a new page. Without the last one, two
/// tabs with a floating button would be an error.
class _TabPages extends StatelessWidget {
  const _TabPages({required this.isActive, required this.child});

  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) => Offstage(
    offstage: !isActive,
    child: TickerMode(
      enabled: isActive,
      child: HeroMode(enabled: isActive, child: child),
    ),
  );
}

/// Shows the tabs at the bottom on a phone and at the side on a wide screen.
class AppShell extends StatelessWidget {
  const AppShell({required this.tabs, required this.shell, super.key});

  final List<AppTab> tabs;
  final StatefulNavigationShell shell;

  void _open(int index) {
    Haptics.tick();
    // Tapping the current tab goes back to its first page.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    // "Back" on another tab goes to the first one before it closes the app.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (wasClosed, _) {
        if (!wasClosed) shell.goBranch(0);
      },
      child: _buildFrame(context),
    );
  }

  Widget _buildFrame(BuildContext context) {
    final page = Column(
      children: [
        Expanded(child: shell),
        const ConnectionBanner(),
      ],
    );
    if (tabs.length < 2) return Material(child: page);

    if (context.isWide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                extended: MediaQuery.sizeOf(context).width >= 1100,
                labelType: MediaQuery.sizeOf(context).width >= 1100
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _open,
                destinations: [
                  for (final tab in tabs)
                    NavigationRailDestination(
                      icon: _TabIcon(tab),
                      selectedIcon: _TabIcon(tab, isSelected: true),
                      label: Text(tab.label(context.l10n)),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: page),
          ],
        ),
      );
    }

    return Scaffold(
      body: page,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.colors.border)),
        ),
        child: NavigationBar(
          height: 64.h,
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _open,
          destinations: [
            for (final tab in tabs)
              NavigationDestination(
                icon: _TabIcon(tab),
                selectedIcon: _TabIcon(tab, isSelected: true),
                label: tab.label(context.l10n),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabIcon extends ConsumerWidget {
  const _TabIcon(this.tab, {this.isSelected = false});

  final AppTab tab;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = Icon(isSelected ? tab.selectedIcon ?? tab.icon : tab.icon);
    final badge = tab.badge;
    final count = badge == null ? 0 : ref.watch(badge);
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      child: icon,
    );
  }
}
