import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';

class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    this.secondary = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(RecipeWizardTheme.buttonRadius),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: RecipeWizardTheme.buttonHeight,
      ),
      child: SizedBox(
        width: double.infinity,
        child: secondary
            ? FilledButton.tonal(
                style: FilledButton.styleFrom(
                  backgroundColor: tokens.highlight,
                  foregroundColor: tokens.ink,
                  shape: shape,
                ),
                onPressed: onPressed,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: tokens.brand,
                  foregroundColor: tokens.selectedButtonForeground,
                  shape: shape,
                ),
                onPressed: onPressed,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
      ),
    );
  }
}
