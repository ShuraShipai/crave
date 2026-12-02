import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';
import 'step_progress_bar.dart';
import 'wizard_back_button.dart';

class RecipeWizardScaffold extends StatelessWidget {
  const RecipeWizardScaffold({
    required this.title,
    required this.step,
    required this.stepName,
    required this.content,
    required this.onBack,
    required this.footer,
    this.trailing,
    super.key,
  });

  final String title;
  final int step;
  final String stepName;
  final Widget content;
  final VoidCallback onBack;
  final Widget footer;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RecipeWizardTheme.pageInset,
              ),
              child: SizedBox(
                height: RecipeWizardTheme.topBarHeight,
                child: Row(
                  children: [
                    SizedBox(
                      width: RecipeWizardTheme.topBarSideSlot,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: WizardBackButton(
                          onPressed: onBack,
                          color: tokens.ink,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(title, style: tokens.screenTitle),
                      ),
                    ),
                    SizedBox(
                      width: RecipeWizardTheme.topBarSideSlot,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: trailing ?? const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RecipeWizardTheme.pageInset,
                0,
                RecipeWizardTheme.pageInset,
                0,
              ),
              child: StepProgressBar(
                step: step,
                color: tokens.brand,
                empty: tokens.highlight,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RecipeWizardTheme.pageInset,
                8,
                RecipeWizardTheme.pageInset,
                10,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Step $step of 5 · $stepName',
                  style: tokens.caption,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  RecipeWizardTheme.pageInset,
                  10,
                  RecipeWizardTheme.pageInset,
                  20,
                ),
                child: content,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(RecipeWizardTheme.pageInset),
          child: footer,
        ),
      ),
    );
  }
}
