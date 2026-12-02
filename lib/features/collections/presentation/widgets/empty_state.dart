import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({required this.title, required this.message, super.key});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: context.colors.peach,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.grid_view_rounded,
              size: 42,
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.headlineLarge.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
