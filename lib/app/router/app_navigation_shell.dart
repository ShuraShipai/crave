import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'route_names.dart';

/// Keeps each top-level destination mounted in its own navigation stack.
class AppNavigationShell extends StatefulWidget {
  const AppNavigationShell({
    required this.cookbook,
    required this.collections,
    required this.shopping,
    required this.profile,
    this.onGenerateRoute,
    this.initialTab = AppTab.cookbook,
    this.onTabSelected,
    super.key,
  });

  final Widget cookbook;
  final Widget collections;
  final Widget shopping;
  final Widget profile;
  final Route<dynamic>? Function(RouteSettings settings)? onGenerateRoute;
  final AppTab initialTab;
  final ValueChanged<AppTab>? onTabSelected;

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell> {
  late AppTab _selectedTab = widget.initialTab;
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    AppTab.values.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  List<Widget> get _tabRoots => [
    widget.cookbook,
    widget.collections,
    widget.shopping,
    widget.profile,
  ];

  void _selectTab(AppTab tab) {
    if (tab == _selectedTab) {
      _navigatorKeys[tab.index].currentState?.popUntil(
        (route) => route.isFirst,
      );
      return;
    }

    setState(() => _selectedTab = tab);
    widget.onTabSelected?.call(tab);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final backgroundColor = theme.brightness == Brightness.dark
        ? AppColors.backgroundDark
        : AppColors.background;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final barBottom = math.max(
      AppSpacing.medium,
      bottomInset + AppSpacing.small,
    );
    final contentBottomPadding =
        AppDimensions.bottomNavigationHeight + barBottom + AppSpacing.medium;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            IndexedStack(
              index: _selectedTab.index,
              children: [
                for (var index = 0; index < _tabRoots.length; index++)
                  Navigator(
                    key: _navigatorKeys[index],
                    onGenerateRoute: (settings) {
                      if (settings.name != null && settings.name != '/') {
                        final route = widget.onGenerateRoute?.call(settings);
                        if (route != null) return route;
                      }
                      return MaterialPageRoute<void>(
                        settings: settings,
                        builder: (_) => Padding(
                          padding: EdgeInsets.only(
                            bottom: contentBottomPadding,
                          ),
                          child: _tabRoots[index],
                        ),
                      );
                    },
                  ),
              ],
            ),
            Positioned(
              left: AppSpacing.medium,
              right: AppSpacing.medium,
              bottom: barBottom,
              child: _buildFloatingTabBar(colorScheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingTabBar(ColorScheme colorScheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabSurface = isDark
        ? AppColors.elevatedSurfaceDark
        : AppColors.elevatedSurface;
    const icons = [
      (Icons.menu_book_outlined, Icons.menu_book),
      (Icons.grid_view_outlined, Icons.grid_view),
      (Icons.shopping_cart_outlined, Icons.shopping_cart),
      (Icons.person_outline, Icons.person),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tabSurface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.47),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SizedBox(
        height: AppDimensions.bottomNavigationHeight,
        child: Row(
          children: [
            for (final tab in AppTab.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: tab == _selectedTab,
                  label: tab.label,
                  child: Tooltip(
                    message: tab.label,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      onTap: () => _selectTab(tab),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            tab == _selectedTab
                                ? icons[tab.index].$2
                                : icons[tab.index].$1,
                            size: AppDimensions.iconLarge,
                            color: tab == _selectedTab
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.xSmall),
                          Text(
                            tab.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(
                              color: tab == _selectedTab
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
