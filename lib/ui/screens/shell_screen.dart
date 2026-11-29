import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_x.dart';
import '../../state/library.dart';
import '../widgets/app_ui.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final savedCount = ref.watch(libraryBadgeProvider);
    final wide = MediaQuery.sizeOf(context).width >= 840;

    Widget libraryIcon(IconData icon) => Badge(
      isLabelVisible: savedCount > 0,
      label: Text(savedCount > 99 ? '99+' : '$savedCount'),
      backgroundColor: Palette.danger,
      textColor: Colors.white,
      offset: const Offset(6, -4),
      child: Icon(icon),
    );

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.explore_outlined),
        selectedIcon: const Icon(Icons.explore_rounded),
        label: l10n.navExplore,
      ),
      NavigationDestination(
        icon: const Icon(Icons.search_outlined),
        selectedIcon: const Icon(Icons.search_rounded),
        label: l10n.navSearch,
      ),
      NavigationDestination(
        icon: const Icon(Icons.grid_view_outlined),
        selectedIcon: const Icon(Icons.grid_view_rounded),
        label: l10n.navBrowse,
      ),
      NavigationDestination(
        icon: libraryIcon(Icons.bookmark_border_rounded),
        selectedIcon: libraryIcon(Icons.bookmark_rounded),
        label: l10n.navLibrary,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings_rounded),
        label: l10n.navSettings,
      ),
    ];

    void select(int index) => navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );

    final navigationBar = Material(
      color: context.isDark ? Palette.darkSurface : context.colors.surface,
      elevation: context.isDark ? 0 : 8,
      shadowColor: Colors.black.withValues(alpha: 0.16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: context.colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: select,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        destinations: destinations,
      ),
    );

    return Scaffold(
      body:
          wide
              ? Row(
                children: [
                  Material(
                    color:
                        context.isDark
                            ? Palette.darkSurface
                            : context.colors.surface,
                    child: SizedBox(
                      width: 220,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                            child: Row(
                              children: [
                                const AppIconBadge(
                                  icon: Icons.radar_rounded,
                                  size: 44,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.appTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.texts.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: NavigationRail(
                              extended: true,
                              selectedIndex: navigationShell.currentIndex,
                              onDestinationSelected: select,
                              backgroundColor: Colors.transparent,
                              labelType: NavigationRailLabelType.none,
                              destinations: [
                                for (final item in destinations)
                                  NavigationRailDestination(
                                    icon: item.icon,
                                    selectedIcon: item.selectedIcon,
                                    label: Text(item.label),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: navigationShell),
                ],
              )
              : navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppBanner(),
            if (!wide)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: navigationBar,
              ),
          ],
        ),
      ),
    );
  }
}
