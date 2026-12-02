import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import 'pill_button.dart';
import 'recipe_wizard_theme.dart';

/// Sheet content asking whether to throw away the recipe being written.
/// Pops true to discard, false to keep editing. Show it with showCraveSheet.
class DiscardRecipeSheet extends StatelessWidget {
  const DiscardRecipeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discard this recipe?',
          style: AppTypography.headlineLarge.copyWith(color: tokens.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'Your changes will be lost.',
          style: AppTypography.body.copyWith(color: tokens.muted),
        ),
        const SizedBox(height: 20),
        PillButton(
          label: 'Keep editing',
          onPressed: () => Navigator.pop(context, false),
        ),
        const SizedBox(height: 10),
        PillButton(
          label: 'Discard',
          secondary: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
