import 'package:crave/core/theme/app_theme.dart';
import 'package:crave/features/cookbook/application/recipe_draft_controller.dart';
import 'package:crave/features/cookbook/presentation/screens/recipe_manual_wizard_screen.dart';
import 'package:crave/features/cookbook/domain/recipe_draft.dart';
import 'package:crave/features/cookbook/domain/recipe_ingredient_draft.dart';
import 'package:crave/features/cookbook/domain/recipe_method_draft.dart';
import 'package:crave/features/cookbook/presentation/widgets/recipe_wizard_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'method, yield, review, and cover match the wizard frames at target sizes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      for (final brightness in [Brightness.light, Brightness.dark]) {
        for (final scale in [1.0, 1.3]) {
          final container = ProviderContainer();
          addTearDown(container.dispose);
          container
              .read(recipeDraftProvider.notifier)
              .start(
                const RecipeDraft(
                  title: 'Chocolate Pancakes',
                  durationMinutes: 30,
                  ingredients: [
                    RecipeIngredientDraft(amount: '200 g', name: 'Plain flour'),
                    RecipeIngredientDraft(amount: '2', name: 'Eggs'),
                    RecipeIngredientDraft(name: 'Milk'),
                  ],
                  method: [
                    RecipeMethodDraft(
                      text: 'Whisk the flour, cocoa and sugar together.',
                      timerMinutes: 10,
                    ),
                    RecipeMethodDraft(text: 'Add the milk and eggs.'),
                  ],
                  portions: 2,
                  yieldUnit: 'portions',
                ),
              );
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: brightness == Brightness.dark
                    ? ThemeMode.dark
                    : ThemeMode.light,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: const RecipeManualWizardScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Next: method'));
          await tester.pumpAndSettle();

          final variant = '${brightness.name}_${scale.toStringAsFixed(1)}';
          await _capture(tester, 'recipe_wizard_${variant}_method.png');
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Next: yield'));
          await tester.pumpAndSettle();
          await _capture(tester, 'recipe_wizard_${variant}_yield.png');
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Continue'));
          await tester.pumpAndSettle();
          await _capture(tester, 'recipe_wizard_${variant}_review.png');
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Save now, fix later'));
          await tester.pumpAndSettle();
          await _capture(tester, 'recipe_wizard_${variant}_cover.png');
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    },
  );
}

Future<void> _capture(WidgetTester tester, String filename) async {
  await expectLater(
    find.byType(RecipeWizardScaffold),
    matchesGoldenFile('goldens/$filename'),
  );
}
