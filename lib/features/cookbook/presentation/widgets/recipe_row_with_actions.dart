import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/recipe.dart';

class RecipeRowWithActions extends StatelessWidget {
  const RecipeRowWithActions({
    required this.recipe,
    this.onTap,
    this.onLongPress,
    super.key,
  });
  final Recipe recipe;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    onLongPress: onLongPress,
    // Design 04, 05: 84 px rows with a hairline underneath.
    child: Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.element),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.peach,
              borderRadius: AppRadius.mediumShape,
            ),
            child: recipe.imagePath != null
                ? Image.file(
                    File(recipe.imagePath!),
                    fit: BoxFit.cover,
                    width: 64,
                    height: 64,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.restaurant, color: AppColors.primary),
                  )
                : const Icon(Icons.restaurant, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.row),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xSmall),
                if (recipe.category != null || recipe.durationMinutes != null)
                  Text(
                    [
                      if (recipe.category != null) recipe.category!,
                      if (recipe.durationMinutes != null)
                        '${recipe.durationMinutes} min',
                    ].join(' · '),
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (recipe.isFavourite)
            const Padding(
              padding: EdgeInsets.only(left: AppSpacing.element),
              child: Icon(Icons.favorite, size: 18, color: AppColors.primary),
            ),
        ],
      ),
    ),
  );
}
