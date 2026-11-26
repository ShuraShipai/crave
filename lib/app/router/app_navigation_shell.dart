import 'package:flutter/material.dart';

import 'route_names.dart';

/// Four-slot navigation boundary for future feature screens.
///
/// This widget requires real screen content from its caller and is not mounted
/// by app startup until those screens are implemented.
class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    required this.cookbook,
    required this.collections,
    required this.shopping,
    required this.profile,
    required this.selectedTab,
    required this.onTabSelected,
    super.key,
  });

  final Widget cookbook;
  final Widget collections;
  final Widget shopping;
  final Widget profile;
  final AppTab selectedTab;
  final ValueChanged<AppTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final screens = [cookbook, collections, shopping, profile];
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(index: selectedTab.index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab.index,
        onDestinationSelected: (index) => onTabSelected(AppTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: colorScheme.primary),
            label: AppTab.cookbook.label,
          ),
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view, color: colorScheme.primary),
            label: AppTab.collections.label,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart, color: colorScheme.primary),
            label: AppTab.shopping.label,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: colorScheme.primary),
            label: AppTab.profile.label,
          ),
        ],
      ),
    );
  }
}
