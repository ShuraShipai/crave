import '../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// One earlier search in the Recent list. Tapping it searches again.
class RecentSearchRow extends StatelessWidget {
  const RecentSearchRow({required this.query, required this.onTap, super.key});

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.element),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.divider)),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, color: context.colors.textPrimary, size: 22),
          const SizedBox(width: AppSpacing.row),
          Expanded(
            child: Text(
              query,
              style: AppTypography.bodyLarge.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
