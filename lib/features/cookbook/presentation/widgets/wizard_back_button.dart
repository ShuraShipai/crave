import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';

class WizardBackButton extends StatelessWidget {
  const WizardBackButton({
    required this.onPressed,
    required this.color,
    super.key,
  });

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: 'Back',
      onPressed: onPressed,
      icon: Icon(Icons.chevron_left, color: color, size: 24),
      constraints: const BoxConstraints.tightFor(
        width: RecipeWizardTheme.backButtonSize,
        height: RecipeWizardTheme.backButtonSize,
      ),
    ),
  );
}
