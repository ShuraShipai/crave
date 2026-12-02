import '../../../../core/theme/crave_colors.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/recipe.dart';

class RecentRecipeTile extends StatelessWidget {
  const RecentRecipeTile({
    required this.recipe,
    required this.onTap,
    this.width = 160,
    super.key,
  });
  final Recipe recipe;
  final VoidCallback onTap;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 110,
              width: double.infinity,
              color: context.colors.peach,
              child: recipe.imagePath == null
                  ? Center(
                      child: Icon(
                        Icons.restaurant,
                        color: context.colors.primary,
                        size: 34,
                      ),
                    )
                  : Image.file(
                      File(recipe.imagePath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(
                          Icons.restaurant,
                          color: context.colors.primary,
                          size: 34,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            recipe.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headlineSmall.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          if (recipe.durationMinutes != null)
            Text(
              '${recipe.durationMinutes} min',
              style: AppTypography.label.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
        ],
      ),
    ),
  );
}
