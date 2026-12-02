import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// A single intake method in the Add a recipe sheet.
class AddRecipeMethodRow extends StatelessWidget {
  const AddRecipeMethodRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null
        ? context.colors.textSecondary.withValues(alpha: 0.55)
        : context.colors.textPrimary;

    return Semantics(
      button: true,
      enabled: onPressed != null,
      hint: onPressed == null
          ? 'This recipe entry method is not available yet.'
          : null,
      child: SizedBox(
        height: 68,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.smallShape,
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.peach,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(
                    icon,
                    color: onPressed == null
                        ? context.colors.textSecondary.withValues(alpha: 0.55)
                        : context.colors.primary,
                    size: AppDimensions.iconLarge,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.row),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyEmphasized.copyWith(
                        color: color,
                      ),
                    ),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onPressed != null)
                Icon(Icons.chevron_right, color: context.colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
