import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../cookbook/presentation/widgets/recipe_cover_image.dart';

/// One collection tile: the first recipe's photo, the name, the recipe count.
class CollectionCard extends StatelessWidget {
  const CollectionCard({
    required this.name,
    required this.count,
    required this.onTap,
    this.coverImagePath,
    super.key,
  });

  final String name;
  final int count;
  final String? coverImagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(24),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: double.infinity,
            height: 150,
            color: context.colors.peach,
            child: RecipeCoverImage(imagePath: coverImagePath, iconSize: 38),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.headlineSmall.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        Text(
          '$count ${count == 1 ? 'recipe' : 'recipes'}',
          style: AppTypography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    ),
  );
}
