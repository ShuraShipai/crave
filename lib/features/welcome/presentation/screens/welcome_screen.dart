import '../../../../core/theme/crave_colors.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/welcome_benefit_row.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onGetStarted, super.key});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final safeInsets = MediaQuery.viewPaddingOf(context);
    final heroTop = safeInsets.top + 84;
    final benefitsTop = heroTop + 56 + AppSpacing.element + 27 + 44;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: context.colors.background,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: context.colors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final ctaBottom = math.max(34.0, safeInsets.bottom);

            return Stack(
              children: [
                Positioned(
                  top: heroTop,
                  left: AppSpacing.large,
                  right: AppSpacing.large,
                  child: Column(
                    children: [
                      Text(
                        'Crave',
                        style: AppTypography.wordmark.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.element),
                      Text(
                        'Every recipe has a place.',
                        textAlign: TextAlign.center,
                        style: AppTypography.italicTagline.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: benefitsTop,
                  left: AppDimensions.screenHorizontalPadding,
                  right: AppDimensions.screenHorizontalPadding,
                  child: const Column(
                    children: [
                      WelcomeBenefitRow(
                        icon: Icons.menu_book_outlined,
                        title: 'Keep every recipe',
                        description: 'Write, scan, paste or save a link',
                      ),
                      WelcomeBenefitRow(
                        icon: Icons.grid_view_outlined,
                        title: 'Scale to any crowd',
                        description:
                            'Change the portions and the amounts follow',
                      ),
                      WelcomeBenefitRow(
                        icon: Icons.local_fire_department_outlined,
                        title: 'Cook with ease',
                        description:
                            'Big steps, timers and a screen that stays on',
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 40,
                  right: 40,
                  bottom: 112,
                  child: Text(
                    'Your recipes and saved links stay on this device.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                Positioned(
                  left: AppDimensions.screenHorizontalPadding,
                  right: AppDimensions.screenHorizontalPadding,
                  bottom: ctaBottom,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.buttonShape,
                      boxShadow: [
                        BoxShadow(
                          color: context.colors.primary.withValues(alpha: 0.25),
                          offset: const Offset(0, 6),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: SizedBox(
                      height: AppDimensions.buttonHeight,
                      child: FilledButton(
                        onPressed: onGetStarted,
                        child: const Text('Get started'),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
