import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/recipe.dart';
import 'recipe_cover_image.dart';

class TodaysPickCard extends StatelessWidget {
  const TodaysPickCard({
    required this.recipe,
    required this.onTap,
    required this.onShuffle,
    super.key,
  });
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onShuffle;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 180,
                width: double.infinity,
                color: context.colors.peach,
                child: RecipeCoverImage(imagePath: recipe.imagePath),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: context.colors.peach,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Today’s pick',
                  style: AppTypography.label.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Material(
                color: context.colors.elevatedSurface,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Show another pick',
                  onPressed: onShuffle,
                  icon: Icon(Icons.shuffle, color: context.colors.textPrimary),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          recipe.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.headlineMedium.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        if (recipe.durationMinutes != null || recipe.portions != null)
          Text(
            [
              if (recipe.durationMinutes != null)
                '${recipe.durationMinutes} min',
              if (recipe.portions != null)
                '${recipe.portions} ${_unit(recipe)}',
            ].join(' · '),
            style: AppTypography.label.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
      ],
    ),
  );

  /// "1 portion", "2 portions": the unit loses its plural s for exactly one.
  static String _unit(Recipe recipe) {
    final unit = recipe.yieldUnit ?? 'portions';
    return recipe.portions == 1 && unit.endsWith('s')
        ? unit.substring(0, unit.length - 1)
        : unit;
  }
}
