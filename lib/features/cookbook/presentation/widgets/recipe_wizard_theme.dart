import 'package:flutter/material.dart';

/// Design tokens measured from recipe wizard frames 14 and 16–19.
@immutable
class RecipeWizardTheme {
  const RecipeWizardTheme({required this.isDark});

  final bool isDark;

  static RecipeWizardTheme of(BuildContext context) => RecipeWizardTheme(
    isDark: Theme.of(context).brightness == Brightness.dark,
  );

  Color get background =>
      isDark ? const Color(0xFF1E1612) : const Color(0xFFFBF6EC);
  Color get ink => isDark ? const Color(0xFFF3E9DC) : const Color(0xFF4A342B);
  Color get muted => isDark ? const Color(0xFFBCAEA2) : const Color(0xFF64524A);
  Color get brand => isDark ? const Color(0xFFE58563) : const Color(0xFFA24A30);
  Color get leaf => isDark ? const Color(0xFFA3B58E) : const Color(0xFF5C7449);
  Color get card => isDark ? const Color(0xFF2A201A) : const Color(0xFFFFFFFF);
  Color get soft => isDark ? const Color(0xFF3A2A22) : const Color(0xFFF5E4D7);
  Color get highlight =>
      isDark ? const Color(0x1FF3E9DC) : const Color(0x144A342B);
  Color get divider =>
      isDark ? const Color(0x1FF3E9DC) : const Color(0x144A342B);
  Color get selectedButtonForeground =>
      isDark ? const Color(0xFF1E1612) : const Color(0xFFFFFFFF);

  static const double pageInset = 20;
  static const double topBarHeight = 52;
  static const double topBarSideSlot = 64;
  static const double progressHeight = 5;
  static const double progressGap = 6;
  static const double bodyGap = 20;
  static const double rowMinHeight = 64;
  static const double reviewRowMinHeight = 48;
  static const double notePadding = 14;
  static const double noteRadius = 16;
  static const double imageRadius = 24;
  static const double sheetRadius = 38;
  static const double buttonHeight = 54;
  static const double buttonRadius = 27;
  static const double backButtonSize = 44;
  static const double yieldButtonSize = 44;
  static const double iconButtonSize = 52;

  TextStyle get screenTitle => const TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w600,
  ).copyWith(color: ink);

  TextStyle get caption => const TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 16,
    height: 1.35,
  ).copyWith(color: muted);

  TextStyle get methodNumber => const TextStyle(
    fontFamily: 'Fraunces',
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w600,
  ).copyWith(color: brand);

  TextStyle get yieldNumber => const TextStyle(
    fontFamily: 'Fraunces',
    fontSize: 72,
    height: 1,
    fontWeight: FontWeight.w600,
  ).copyWith(color: ink);

  TextStyle get reviewTitle => const TextStyle(
    fontFamily: 'Fraunces',
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w600,
  ).copyWith(color: ink);
}
