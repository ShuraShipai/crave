import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppTypography.screenTitle.copyWith(
      color: context.colors.textPrimary,
    ),
  );
}
