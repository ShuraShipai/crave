/// Central identifier for the initial, content-free application route.
abstract final class AppRouteNames {
  static const String root = '/';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String cookbookHome = '/cookbook';
  static const String pasteLink = '/cookbook/paste-link';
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
