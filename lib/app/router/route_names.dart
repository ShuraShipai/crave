/// Central identifier for the initial, content-free application route.
abstract final class AppRouteNames {
  static const String root = '/';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String addRecipe = '/add-recipe';
  static const String cookbookHome = '/cookbook';
  static const String pasteLink = '/cookbook/paste-link';
  static const String pasteText = '/cookbook/paste-text';
  static const String newRecipe = '/recipe/new';
  static const String scanPermission = '/recipe/scan-permission';
  static const String photosPermission = '/recipe/photos-permission';
  static const String scan = '/recipe/scan';
  static const String screenshot = '/recipe/screenshot';
  static const String scanCrop = '/recipe/scan-crop';
  static const String reading = '/recipe/reading';
  static const String cameraAccessOff = '/recipe/camera-access-off';
  static const String photosAccessOff = '/recipe/photos-access-off';
  static const String importProgress = '/cookbook/import/progress';
  static const String importNotFound = '/cookbook/import/not-found';
  static const String importFailed = '/cookbook/import/failed';
  static const String preferences = '/profile/preferences';
  static const String savedLinks = '/cookbook/saved-links';
  static const String search = '/search';
  static const String collection = '/collection';
  static const String recipe = '/recipe';
}

/// The four top-level destinations mounted by the application shell.
enum AppTab {
  cookbook('Cookbook'),
  collections('Collections'),
  shopping('Shopping'),
  profile('Profile');

  const AppTab(this.label);

  final String label;
}
