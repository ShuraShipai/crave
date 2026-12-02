import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: AppTypography.headlineMedium.copyWith(
            fontSize: 22,
            color: context.colors.textPrimary,
          ),
        ),
      ),
      if (actionLabel != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel!,
            style: AppTypography.bodyEmphasized.copyWith(
              color: context.colors.primary,
            ),
          ),
        ),
    ],
  );
}
