import '../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../onboarding_complete_provider.dart';
import '../../core/theme/app_radius.dart';
import '../../features/cookbook/presentation/screens/cookbook_home_screen.dart';
import '../../features/cookbook/presentation/screens/paste_link_screen.dart';
import '../../features/cookbook/presentation/screens/paste_text_screen.dart';
import '../../features/cookbook/presentation/screens/recipe_image_import_screen.dart';
import '../../features/cookbook/presentation/screens/recipe_manual_wizard_screen.dart';
import '../../features/cookbook/presentation/screens/camera_permission_screen.dart';
import '../../features/cookbook/presentation/screens/photos_permission_screen.dart';
import '../../features/cookbook/presentation/screens/camera_access_off_screen.dart';
import '../../features/cookbook/presentation/screens/photos_access_off_screen.dart';
import '../../features/cookbook/presentation/screens/recipe_reading_screen.dart';
import '../../features/cookbook/presentation/screens/recipe_scan_crop_screen.dart';
import '../../features/cookbook/presentation/screens/recipe_import_progress_screen.dart';
import '../../features/cookbook/presentation/screens/recipe_not_found_screen.dart';
import '../../features/cookbook/presentation/screens/link_import_failed_screen.dart';
import '../../features/cookbook/application/recipe_draft_controller.dart';
import '../../features/cookbook/presentation/screens/recipe_detail_screen.dart';
import '../../features/cookbook/presentation/screens/saved_links_screen.dart';
import '../../features/collections/presentation/screens/collections_screen.dart';
import '../../features/collections/presentation/screens/collection_detail_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/cookbook/presentation/widgets/add_recipe_sheet.dart';
import '../../features/launch/presentation/screens/launch_screen.dart';
import '../../features/profile/presentation/screens/preferences_screen.dart';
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
      case AppRouteNames.preferences:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PreferencesScreen(),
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
            collections: const CollectionsScreen(),
            shopping: const ShoppingScreen(),
            profile: const ProfileScreen(),
            onGenerateRoute: onGenerateRoute,
          ),
        );
      case AppRouteNames.cookbookHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CookbookHomeScreen(),
        );
      case AppRouteNames.addRecipe:
        return ModalBottomSheetRoute<void>(
          settings: settings,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.sheetShape,
          ),
          builder: (sheetContext) => Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(38),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: sheetContext.colors.background,
                ),
                child: SingleChildScrollView(
                  child: AddRecipeSheet(
                    onPasteLink: () {
                      _clearDraft(sheetContext);
                      Navigator.of(sheetContext).pop();
                      navigatorKey.currentState?.pushNamed(
                        AppRouteNames.pasteLink,
                      );
                    },
                    onScanPage: () {
                      _clearDraft(sheetContext);
                      Navigator.of(sheetContext).pop();
                      navigatorKey.currentState?.pushNamed(
                        '/recipe/scan-permission',
                      );
                    },
                    onChooseScreenshot: () {
                      _clearDraft(sheetContext);
                      Navigator.of(sheetContext).pop();
                      navigatorKey.currentState?.pushNamed(
                        '/recipe/photos-permission',
                      );
                    },
                    onPasteText: () {
                      _clearDraft(sheetContext);
                      Navigator.of(sheetContext).pop();
                      navigatorKey.currentState?.pushNamed(
                        AppRouteNames.pasteText,
                      );
                    },
                    onWriteItYourself: () {
                      _clearDraft(sheetContext);
                      Navigator.of(sheetContext).pop();
                      navigatorKey.currentState?.pushNamed(
                        AppRouteNames.newRecipe,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      case AppRouteNames.scanPermission:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CameraPermissionScreen(),
        );
      case AppRouteNames.photosPermission:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PhotosPermissionScreen(),
        );
      case AppRouteNames.scan:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              const RecipeImageImportScreen(mode: RecipeImageImportMode.scan),
        );
      case AppRouteNames.screenshot:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RecipeImageImportScreen(
            mode: RecipeImageImportMode.screenshot,
          ),
        );
      case AppRouteNames.scanCrop:
        final imagePath = settings.arguments;
        if (imagePath is! String) {
          throw FlutterError('An image path is required for scan cropping.');
        }
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (_) => RecipeScanCropScreen(imagePath: imagePath),
        );
      case AppRouteNames.reading:
        final imagePath = settings.arguments;
        if (imagePath is! String) {
          throw FlutterError('An image path is required for recipe reading.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => RecipeReadingScreen(imagePath: imagePath),
        );
      case AppRouteNames.cameraAccessOff:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CameraAccessOffScreen(),
        );
      case AppRouteNames.photosAccessOff:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PhotosAccessOffScreen(),
        );
      case AppRouteNames.pasteLink:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => const PasteLinkScreen(),
        );
      case AppRouteNames.pasteText:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PasteTextScreen(),
        );
      case AppRouteNames.importProgress:
        final args = settings.arguments;
        if (args is! RecipeImportProgressArgs) {
          throw FlutterError('Import progress arguments are required.');
        }
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => RecipeImportProgressScreen(
            task: args.task,
            stage: args.stage,
            onCancel: args.onCancel,
            uri: args.uri,
          ),
        );
      case AppRouteNames.importNotFound:
        final args = settings.arguments;
        if (args is! RecipeNotFoundArgs) {
          throw FlutterError('Recipe not found arguments are required.');
        }
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) =>
              RecipeNotFoundScreen(uri: args.uri, message: args.message),
        );
      case AppRouteNames.importFailed:
        final uri = settings.arguments;
        if (uri is! Uri) throw FlutterError('A link URI is required.');
        return MaterialPageRoute<LinkImportFailedAction>(
          settings: settings,
          builder: (_) => LinkImportFailedScreen(uri: uri),
        );
      case AppRouteNames.newRecipe:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RecipeManualWizardScreen(),
        );
      case AppRouteNames.savedLinks:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SavedLinksScreen(),
        );
      case AppRouteNames.search:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SearchScreen(),
        );
      case AppRouteNames.collection:
        final collectionId = settings.arguments;
        if (collectionId is! String) {
          throw FlutterError('A collection ID is required for this route.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CollectionDetailScreen(collectionId: collectionId),
        );
      case AppRouteNames.recipe:
        final recipeId = settings.arguments;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => RecipeDetailScreen(recipeId: recipeId as String),
        );
      default:
        throw FlutterError('No route is registered for "${settings.name}".');
    }
  }

  static void _clearDraft(BuildContext context) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(recipeDraftProvider.notifier).startBlank();
  }
}
