import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

/// The two first-run actions shown on the empty Cookbook design.
class EmptyCookbookActions extends StatelessWidget {
  const EmptyCookbookActions({
    required this.onPasteLink,
    required this.onAddAnotherWay,
    super.key,
  });

  final VoidCallback? onPasteLink;
  final VoidCallback? onAddAnotherWay;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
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
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPasteLink,
              icon: const Icon(Icons.link, size: AppDimensions.iconLarge),
              label: const Text('Paste a link'),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.compact),
        SizedBox(
          height: AppDimensions.buttonHeight,
          width: double.infinity,
          child: FilledButton(
            onPressed: onAddAnotherWay,
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.divider,
              foregroundColor: context.colors.textPrimary,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.buttonShape,
              ),
            ),
            child: const Text('Add another way'),
          ),
        ),
      ],
    );
  }
}
