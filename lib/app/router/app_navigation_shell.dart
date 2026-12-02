import '../../core/theme/crave_colors.dart';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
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
        : context.colors.background;
    // Design 32: the pill floats 24 px above the bottom edge of the phone.
    const barBottom = 24.0;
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
        : context.colors.elevatedSurface;
    const icons = [
      (Icons.menu_book_outlined, Icons.menu_book),
      (Icons.grid_view_outlined, Icons.grid_view),
      (Icons.shopping_cart_outlined, Icons.shopping_cart),
      (Icons.person_outline, Icons.person),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x334A342B),
            offset: Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tabSurface.withValues(alpha: isDark ? 0.72 : 0.78),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.47),
                width: 0.5,
              ),
            ),
            child: SizedBox(
              height: AppDimensions.bottomNavigationHeight,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    for (final tab in AppTab.values)
                      Expanded(
                        child: _buildTabItem(
                          tab: tab,
                          icon: icons[tab.index],
                          colorScheme: colorScheme,
                          isDark: isDark,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required AppTab tab,
    required (IconData, IconData) icon,
    required ColorScheme colorScheme,
    required bool isDark,
  }) {
    final selected = tab == _selectedTab;
    final color = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: Tooltip(
        message: tab.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _selectTab(tab),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected
                  ? (isDark ? AppColors.dividerDark : context.colors.divider)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? icon.$2 : icon.$1, size: 24, color: color),
                Text(
                  tab.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: AppTypography.label.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
