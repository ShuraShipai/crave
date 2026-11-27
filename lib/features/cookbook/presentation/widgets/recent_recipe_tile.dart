import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'recipe_data.dart';

class RecentRecipeTile extends StatelessWidget {
  const RecentRecipeTile({
    required this.recipe,
    required this.onTap,
    super.key,
  });
  final Recipe recipe;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 160,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.peach,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(
              child: Icon(Icons.restaurant, color: AppColors.primary, size: 34),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            recipe.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headlineSmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '${recipe.durationMinutes} min',
            style: AppTypography.label.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  );
}
