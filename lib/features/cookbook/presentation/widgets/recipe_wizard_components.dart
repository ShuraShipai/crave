import 'package:flutter/material.dart';

import 'recipe_wizard_theme.dart';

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
                        child: _BackButton(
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

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed, required this.color});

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

class YieldSegmentedControl extends StatelessWidget {
  const YieldSegmentedControl({
    required this.values,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.highlight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final value in values)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: Material(
                  color: value == selected ? tokens.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelected(value),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            value[0].toUpperCase() + value.substring(1),
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: tokens.ink,
                              fontWeight: value == selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
