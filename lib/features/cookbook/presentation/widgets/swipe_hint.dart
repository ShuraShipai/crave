import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_typography.dart';

class SwipeHint extends StatelessWidget {
  const SwipeHint({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 20),
    child: Text(
      'Swipe right to favourite. Swipe left to delete. Undo shows for a few seconds.',
      style: AppTypography.label.copyWith(color: context.colors.textSecondary),
    ),
  );
}
