import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';

class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    required this.step,
    required this.color,
    required this.empty,
    super.key,
  });

  final int step;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      5,
      (index) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(
            right: index == 4 ? 0 : RecipeWizardTheme.progressGap,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: index < step ? color : empty,
              borderRadius: BorderRadius.circular(3),
            ),
            child: const SizedBox(height: RecipeWizardTheme.progressHeight),
          ),
        ),
      ),
    ),
  );
}
