import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/recipe.dart';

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
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.peach,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Icon(
                  Icons.restaurant,
                  size: 56,
                  color: AppColors.primary,
                ),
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
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Today’s pick',
                  style: AppTypography.label.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Material(
                color: AppColors.elevatedSurface,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Show another pick',
                  onPressed: onShuffle,
                  icon: const Icon(Icons.shuffle, color: AppColors.textPrimary),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          recipe.title,
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        if (recipe.durationMinutes != null || recipe.portions != null)
          Text(
            [
              if (recipe.durationMinutes != null)
                '${recipe.durationMinutes} min',
              if (recipe.portions != null)
                '${recipe.portions} ${recipe.yieldUnit ?? 'portions'}',
            ].join(' · '),
            style: AppTypography.label.copyWith(color: AppColors.textSecondary),
          ),
      ],
    ),
  );
}
