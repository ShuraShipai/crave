/// Central identifier for the initial, content-free application route.
abstract final class AppRouteNames {
  static const String root = '/';
}

/// The four top-level destinations established by the product reference.
///
/// These identify shell slots only; they are not registered routes until the
/// corresponding product screens exist.
enum AppTab {
  cookbook('Cookbook'),
  collections('Collections'),
  shopping('Shopping'),
  profile('Profile');

  const AppTab(this.label);

  final String label;
}
