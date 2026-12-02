import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The colours that change between light and dark, picked from the current
/// theme. Use `context.colors.textPrimary` instead of `AppColors.textPrimary`
/// so a screen follows the Appearance setting.
class CraveColors {
  const CraveColors._(this.isDark);

  static const light = CraveColors._(false);
  static const dark = CraveColors._(true);

  final bool isDark;

  Color get primary => isDark ? AppColors.primaryDark : AppColors.primary;
  Color get secondary => isDark ? AppColors.secondaryDark : AppColors.secondary;
  Color get background =>
      isDark ? AppColors.backgroundDark : AppColors.background;
  Color get surface => isDark ? AppColors.surfaceDark : AppColors.surface;
  Color get elevatedSurface =>
      isDark ? AppColors.elevatedSurfaceDark : AppColors.elevatedSurface;
  Color get peach => isDark ? AppColors.peachDark : AppColors.peach;
  Color get textPrimary =>
      isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
  Color get textSecondary =>
      isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;
  Color get border => isDark ? AppColors.borderDark : AppColors.border;
  Color get divider => isDark ? AppColors.dividerDark : AppColors.divider;
  Color get success => isDark ? AppColors.successDark : AppColors.success;
}

extension CraveColorsContext on BuildContext {
  CraveColors get colors => Theme.of(this).brightness == Brightness.dark
      ? CraveColors.dark
      : CraveColors.light;
}
