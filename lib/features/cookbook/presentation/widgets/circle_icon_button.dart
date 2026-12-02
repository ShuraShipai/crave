import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = RecipeWizardTheme.iconButtonSize,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Material(
      color: tokens.card,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: tokens.ink.withValues(alpha: .14),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        color: tokens.ink,
        constraints: BoxConstraints.tightFor(width: size, height: size),
      ),
    );
  }
}
