import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type scale and font families specified by the Crave design reference.
/// Font files are bundled in assets/fonts (Fraunces, DM Sans, Caveat; OFL).
abstract final class AppTypography {
  static const String displayFontFamily = 'Fraunces';
  static const String bodyFontFamily = 'DM Sans';
  static const String handwrittenFontFamily = 'Caveat';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const TextStyle wordmark = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 56,
    height: 1,
    letterSpacing: -1.2,
    fontWeight: semibold,
  );
  static const TextStyle display = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 72,
    height: 1,
    fontWeight: semibold,
  );
  static const TextStyle screenTitle = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 34,
    height: 1.1,
    fontWeight: semibold,
  );
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 28,
    height: 1.15,
    fontWeight: semibold,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 22,
    height: 1.2,
    fontWeight: semibold,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 19,
    height: 1.25,
    fontWeight: semibold,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 17,
    height: 1.35,
  );
  static const TextStyle body = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 16,
    height: 1.35,
  );
  static const TextStyle bodyEmphasized = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 16,
    height: 1.35,
    fontWeight: semibold,
  );
  static const TextStyle label = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 14,
    height: 1.35,
  );
  static const TextStyle button = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 17,
    height: 1.2,
    fontWeight: semibold,
  );
  static const TextStyle step = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 32,
    height: 1.25,
    fontWeight: medium,
  );
  static const TextStyle handwritten = TextStyle(
    fontFamily: handwrittenFontFamily,
    fontSize: 26,
    height: 1.5,
    fontWeight: bold,
  );
  static const TextStyle italicTagline = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 20,
    height: 1.35,
    fontStyle: FontStyle.italic,
  );

  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) => TextTheme(
    displayLarge: display.copyWith(color: primary),
    displayMedium: screenTitle.copyWith(color: primary),
    headlineLarge: headlineLarge.copyWith(color: primary),
    headlineMedium: headlineMedium.copyWith(color: primary),
    headlineSmall: headlineSmall.copyWith(color: primary),
    bodyLarge: bodyLarge.copyWith(color: primary),
    bodyMedium: body.copyWith(color: primary),
    bodySmall: label.copyWith(color: secondary),
    labelLarge: button.copyWith(color: primary),
    labelMedium: label.copyWith(color: primary),
    labelSmall: label.copyWith(color: secondary),
  );

  static TextTheme lightTextTheme = textTheme(
    primary: AppColors.textPrimary,
    secondary: AppColors.textSecondary,
  );
  static TextTheme darkTextTheme = textTheme(
    primary: AppColors.textPrimaryDark,
    secondary: AppColors.textSecondaryDark,
  );
}
