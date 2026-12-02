import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';

class InfoNote extends StatelessWidget {
  const InfoNote({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(RecipeWizardTheme.notePadding),
      decoration: BoxDecoration(
        color: tokens.soft,
        borderRadius: BorderRadius.circular(RecipeWizardTheme.noteRadius),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: tokens.ink),
        child: child,
      ),
    );
  }
}
