import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../onboarding_complete_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../features/cookbook/presentation/screens/cookbook_home_screen.dart';
import '../../features/cookbook/presentation/screens/paste_link_screen.dart';
import '../../features/cookbook/presentation/widgets/add_recipe_sheet.dart';
import '../../features/cookbook/presentation/widgets/empty_state.dart';
import '../../features/launch/presentation/screens/launch_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/shopping/presentation/screens/shopping_screen.dart';
import '../../features/welcome/presentation/screens/welcome_screen.dart';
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
      case AppRouteNames.welcome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => WelcomeScreen(
            onGetStarted: () async {
              await ProviderScope.containerOf(
                context,
                listen: false,
              ).read(onboardingCompleteProvider.notifier).markComplete();
              navigatorKey.currentState?.pushNamedAndRemoveUntil(
                AppRouteNames.home,
                (route) => false,
              );
            },
          ),
        );
      case AppRouteNames.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AppNavigationShell(
            cookbook: const CookbookHomeScreen(),
            collections: const Scaffold(
              body: SafeArea(
                child: EmptyState(
                  title: 'Collections',
                  message: 'Your collections will appear here.',
                ),
              ),
            ),
            shopping: const ShoppingScreen(),
            profile: const ProfileScreen(),
          ),
        );
      case AppRouteNames.cookbookHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) {
            Future<void> openPasteLink() async {
              final saved = await navigatorKey.currentState?.pushNamed<bool>(
                AppRouteNames.pasteLink,
              );
              if (saved == true && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Link saved on this device.')),
                );
              }
            }

            return CookbookHomeScreen(
              onPasteLink: () => openPasteLink(),
              onAddAnotherWay: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.sheetShape,
                  ),
                  builder: (sheetContext) => Container(
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppRadius.sheetShape,
                    ),
                    child: AddRecipeSheet(
                      onPasteLink: () {
                        Navigator.of(sheetContext).pop();
                        openPasteLink();
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      case AppRouteNames.pasteLink:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => const PasteLinkScreen(),
        );
      default:
        throw FlutterError('No route is registered for "${settings.name}".');
    }
  }
}
