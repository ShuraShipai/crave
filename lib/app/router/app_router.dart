import 'package:flutter/material.dart';

import '../../features/launch/presentation/screens/launch_screen.dart';
import 'app_navigation_shell.dart';
import 'route_names.dart';

/// Central built-in Navigator configuration.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Builds the launch screen at the app root.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouteNames.root:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LaunchScreen(),
        );
      default:
        throw FlutterError('No route is registered for "${settings.name}".');
    }
  }

  /// Composes real feature screens into the four-destination shell.
  ///
  /// A caller owns selected-tab state. This keeps tab navigation explicit
  /// until the product screens and their back-stack behavior are defined.
  static Widget buildNavigationShell({
    required Widget cookbook,
    required Widget collections,
    required Widget shopping,
    required Widget profile,
    required AppTab selectedTab,
    required ValueChanged<AppTab> onTabSelected,
  }) => AppNavigationShell(
    cookbook: cookbook,
    collections: collections,
    shopping: shopping,
    profile: profile,
    selectedTab: selectedTab,
    onTabSelected: onTabSelected,
  );
}
