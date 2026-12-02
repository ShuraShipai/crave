import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'pill_button.dart';

/// One answer in a [ChoiceSheet].
class SheetChoice<T> {
  const SheetChoice(this.label, this.value, {this.secondary = false});

  final String label;
  final T value;
  final bool secondary;
}

/// Sheet content that asks a question and pops the value of the chosen
/// answer. Used instead of confirmation dialogs.
class ChoiceSheet<T> extends StatelessWidget {
  const ChoiceSheet({
    required this.title,
    required this.choices,
    this.message,
    super.key,
  });

  final String title;
  final String? message;
  final List<SheetChoice<T>> choices;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: AppTypography.headlineLarge.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      if (message != null) ...[
        const SizedBox(height: 8),
        Text(
          message!,
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
      const SizedBox(height: 20),
      for (var i = 0; i < choices.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        PillButton(
          label: choices[i].label,
          secondary: choices[i].secondary,
          onPressed: () => Navigator.pop(context, choices[i].value),
        ),
      ],
    ],
  );
}
