import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class CollectionCard extends StatelessWidget {
  const CollectionCard({
    required this.name,
    required this.count,
    required this.onTap,
    this.coverUrl,
    super.key,
  });

  final String name;
  final int count;
  final String? coverUrl;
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
          child: SizedBox(
            width: double.infinity,
            height: 150,
            child: coverUrl == null || coverUrl!.isEmpty
                ? _placeholder()
                : Image.network(
                    coverUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _placeholder(),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          '$count ${count == 1 ? 'recipe' : 'recipes'}',
          style: AppTypography.label.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ),
  );

  Widget _placeholder() => ColoredBox(
    color: AppColors.peach,
    child: Center(
      child: Icon(
        Icons.restaurant_menu,
        size: 38,
        color: AppColors.primary.withValues(alpha: .55),
      ),
    ),
  );
}
