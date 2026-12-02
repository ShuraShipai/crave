import '../../../../core/theme/crave_colors.dart';
import 'dart:io';

import 'package:flutter/material.dart';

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
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.divider)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.colors.peach,
              borderRadius: AppRadius.mediumShape,
            ),
            child: recipe.imagePath != null
                ? Image.file(
                    File(recipe.imagePath!),
                    fit: BoxFit.cover,
                    width: 64,
                    height: 64,
                    errorBuilder: (_, _, _) =>
                        Icon(Icons.restaurant, color: context.colors.primary),
                  )
                : Icon(Icons.restaurant, color: context.colors.primary),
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
                    color: context.colors.textPrimary,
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
                      color: context.colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (recipe.isFavourite)
            Padding(
              padding: EdgeInsets.only(left: AppSpacing.element),
              child: Icon(
                Icons.favorite,
                size: 18,
                color: context.colors.primary,
              ),
            ),
        ],
      ),
    ),
  );
}
