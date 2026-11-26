import 'package:flutter/material.dart';

/// Colors taken from the Crave iOS design reference.
abstract final class AppColors {
  static const Color primary = Color(0xFFA24A30);
  static const Color primaryDark = Color(0xFFE58563);
  static const Color secondary = Color(0xFF5C7449);
  static const Color secondaryDark = Color(0xFFA3B58E);
  static const Color accent = Color(0xFFE8B84A);

  static const Color background = Color(0xFFFBF6EC);
  static const Color backgroundDark = Color(0xFF1E1612);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2A201A);
  static const Color elevatedSurface = Color(0xFFFFFCF6);
  static const Color elevatedSurfaceDark = Color(0xFF2A201A);
  static const Color peach = Color(0xFFF5E4D7);
  static const Color peachDark = Color(0xFF3A2A22);

  static const Color textPrimary = Color(0xFF4A342B);
  static const Color textPrimaryDark = Color(0xFFF3E9DC);
  static const Color textSecondary = Color(0xFF64524A);
  static const Color textSecondaryDark = Color(0xFFBCAEA2);

  static const Color border = Color(0x224A342B);
  static const Color borderDark = Color(0x33F3E9DC);
  static const Color divider = Color(0x144A342B);
  static const Color dividerDark = Color(0x1FF3E9DC);
  static const Color overlay = Color(0x66000000);

  static const Color success = secondary;
  static const Color successDark = secondaryDark;
  static const Color warning = accent;
  static const Color error = Color(0xFFB3261E);
  static const Color destructive = error;
  static const Color white = Color(0xFFFFFFFF);
}
