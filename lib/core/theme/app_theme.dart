import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_radius.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? AppColors.backgroundDark : AppColors.background;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surface;
    final primary = isDark ? AppColors.primaryDark : AppColors.primary;
    final foreground = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimary;
    final muted = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;
    final border = isDark ? AppColors.borderDark : AppColors.border;
    final divider = isDark ? AppColors.dividerDark : AppColors.divider;
    final textTheme = isDark
        ? AppTypography.darkTextTheme
        : AppTypography.lightTextTheme;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? AppColors.backgroundDark : AppColors.white,
      secondary: isDark ? AppColors.secondaryDark : AppColors.secondary,
      onSecondary: isDark ? AppColors.backgroundDark : AppColors.white,
      error: AppColors.error,
      onError: AppColors.white,
      surface: surface,
      onSurface: foreground,
      surfaceContainerHighest: isDark ? AppColors.peachDark : AppColors.peach,
      onSurfaceVariant: muted,
      outline: border,
      outlineVariant: divider,
      shadow: const Color(0x26000000),
      scrim: AppColors.overlay,
      inverseSurface: isDark ? AppColors.background : AppColors.textPrimary,
      onInverseSurface: isDark ? AppColors.textPrimary : AppColors.background,
      inversePrimary: isDark ? AppColors.primary : AppColors.primaryDark,
      surfaceTint: primary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: divider,
      iconTheme: IconThemeData(color: foreground, size: AppDimensions.icon),
      primaryIconTheme: IconThemeData(color: foreground),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.bodyEmphasized.copyWith(
          color: foreground,
        ),
        iconTheme: IconThemeData(color: foreground, size: AppDimensions.icon),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.buttonHeight),
          backgroundColor: primary,
          foregroundColor: isDark ? AppColors.backgroundDark : AppColors.white,
          textStyle: AppTypography.button,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonShape,
          ),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.buttonHeight),
          backgroundColor: primary,
          foregroundColor: isDark ? AppColors.backgroundDark : AppColors.white,
          textStyle: AppTypography.button,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonShape,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.buttonHeight),
          foregroundColor: foreground,
          textStyle: AppTypography.button,
          side: BorderSide(color: border),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonShape,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: AppTypography.button,
          minimumSize: const Size(
            AppDimensions.touchTarget,
            AppDimensions.touchTarget,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.dividerDark : AppColors.divider,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        hintStyle: AppTypography.body.copyWith(color: muted),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.mediumShape,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mediumShape,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumShape,
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mediumShape,
          borderSide: BorderSide(color: AppColors.error),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardShape),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetShape),
        titleTextStyle: AppTypography.headlineLarge.copyWith(color: foreground),
        contentTextStyle: AppTypography.body.copyWith(color: foreground),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: background,
        elevation: 0,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetShape),
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? surface : AppColors.elevatedSurface,
        contentTextStyle: AppTypography.body.copyWith(color: foreground),
        actionTextColor: primary,
        elevation: 3,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.mediumShape,
        ),
      ),
    );
  }
}
