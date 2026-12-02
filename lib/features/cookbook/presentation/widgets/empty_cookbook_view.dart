import '../../../../core/theme/crave_colors.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typography.dart';
import 'empty_cookbook_actions.dart';
import 'empty_cookbook_illustration.dart';

/// The whole empty Cookbook screen from design 32: no header or search,
/// centred bowl and words, buttons pinned just above the tab bar.
class EmptyCookbookView extends StatelessWidget {
  const EmptyCookbookView({
    required this.onPasteLink,
    required this.onAddAnotherWay,
    super.key,
  });

  final VoidCallback? onPasteLink;
  final VoidCallback? onAddAnotherWay;

  /// Design 32 puts the bowl 105 px below the top (measured on the render) of the phone.
  static const double _designTop = 105;
  static const double _buttonsBottomGap = 20;

  @override
  Widget build(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            children: [
              SizedBox(height: math.max(24, _designTop - statusBar)),
              const ClipOval(child: EmptyCookbookIllustration()),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    Text(
                      'Your kitchen is waiting',
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineLarge.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add the first recipe you grew up with.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.screenHorizontalPadding,
                  24,
                  AppDimensions.screenHorizontalPadding,
                  _buttonsBottomGap,
                ),
                child: EmptyCookbookActions(
                  onPasteLink: onPasteLink,
                  onAddAnotherWay: onAddAnotherWay,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
