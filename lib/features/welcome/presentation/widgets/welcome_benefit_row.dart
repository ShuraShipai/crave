import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

class WelcomeBenefitRow extends StatelessWidget {
  const WelcomeBenefitRow({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 76),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.peach,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 52,
                child: Icon(
                  icon,
                  color: context.colors.primary,
                  size: 24,
                  semanticLabel: null,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyLarge.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                  Text(
                    description,
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
