import 'package:crave/features/cookbook/application/recipe_draft_controller.dart';
import 'package:crave/features/cookbook/application/recipe_text_parser.dart';
import 'package:crave/features/cookbook/presentation/screens/paste_text_screen.dart';
import 'package:crave/features/cookbook/presentation/screens/recipe_manual_wizard_screen.dart';
import 'package:crave/features/cookbook/presentation/screens/camera_permission_screen.dart';
import 'package:crave/features/cookbook/application/recipes_provider.dart';
import 'package:crave/features/cookbook/data/recipe_store.dart';
import 'package:crave/features/cookbook/domain/recipe.dart';
import 'package:crave/features/cookbook/domain/recipe_draft.dart';
import 'package:crave/features/cookbook/domain/recipe_ingredient_draft.dart';
import 'package:crave/features/collections/presentation/screens/collections_screen.dart'
    show CollectionRecord, CollectionStore, collectionStoreProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'text parser builds ingredients before method and preserves source URL',
    () {
      final draft = recipeDraftFromText(
        'Pancakes\nServes 4\nIngredients:\n1 cup flour\n2 eggs\nMethod:\n1. Mix together',
        sourceUrl: 'https://example.com/pancakes',
      );
      expect(draft.title, 'Pancakes');
      expect(draft.portions, 4);
      expect(draft.ingredients.map((item) => item.name), ['flour', 'eggs']);
      expect(draft.ingredients.first.amount, '1');
      expect(draft.ingredients.first.unit, 'cup');
      expect(draft.method.single.text, 'Mix together');
      expect(draft.sourceUrl, 'https://example.com/pancakes');
    },
  );

  testWidgets('Paste text entrance opens wizard step one with parsed draft', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: const PasteTextScreen(),
          routes: {'/recipe/new': (_) => const RecipeManualWizardScreen()},
        ),
      ),
    );
    await tester.enterText(
      find.byType(TextField),
      'Pancakes\nIngredients:\n1 cup flour\nMethod:\nMix the batter',
    );
    await tester.tap(find.text('Convert to recipe'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('flour'), findsOneWidget);
  });

  testWidgets('manual entry starts the same wizard with a blank draft', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(recipeDraftProvider.notifier).start();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RecipeManualWizardScreen()),
      ),
    );
    expect(find.text('Step 1 of 5 · Recipe'), findsOneWidget);
    expect(find.text('Recipe name'), findsOneWidget);
    expect(container.read(recipeDraftProvider).title, isEmpty);
  });

  testWidgets('wizard screens fit and collection entry is deferred', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1179, 2556);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final brightness in [Brightness.light, Brightness.dark]) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(recipeDraftProvider.notifier).start();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(brightness: brightness),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  brightness == Brightness.dark ? 1.3 : 1,
                ),
              ),
              child: child!,
            ),
            home: const RecipeManualWizardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 5 · Recipe'), findsOneWidget);
      expect(find.text('Category (optional)'), findsNothing);
      expect(find.byType(TextField), findsAtLeastNWidgets(1));

      await tester.enterText(find.byType(TextField).first, 'Test recipe');
      await tester.tap(find.text('Next: method'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 5 · Method'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Next: yield'));
      await tester.pumpAndSettle();
      expect(find.text('Portions'), findsOneWidget);
      expect(find.text('Batches'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Step 4 of 5 · Review'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Save now, fix later'));
      await tester.pumpAndSettle();
      expect(find.text('Step 5 of 5 · Cover'), findsOneWidget);
      expect(find.text('Save recipe'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets(
    'review only advances; cover save opens details and clears flow',
    (tester) async {
      final store = _MemoryRecipeStore();
      final collectionStore = _MemoryCollectionStore([
        const CollectionRecord(id: 'moms', name: "Mom's recipes"),
      ]);
      final container = ProviderContainer(
        overrides: [
          recipeStoreProvider.overrideWithValue(store),
          collectionStoreProvider.overrideWithValue(collectionStore),
        ],
      );
      addTearDown(container.dispose);
      container
          .read(recipeDraftProvider.notifier)
          .start(
            const RecipeDraft(title: 'Test pancakes', category: 'Moms recipe'),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('/recipe/new'),
                  child: const Text('Start add flow'),
                ),
              ),
            ),
            onGenerateRoute: (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => settings.name == '/recipe/new'
                  ? const RecipeManualWizardScreen()
                  : Scaffold(
                      body: Center(
                        child: Text('Recipe Details ${settings.arguments}'),
                      ),
                    ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Start add flow'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 5 · Recipe'), findsOneWidget);
      await tester.tap(find.text('Next: method'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 5 · Method'), findsOneWidget);
      await tester.tap(find.text('Next: yield'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 5 · Yield'), findsOneWidget);
      final portionsLabel = tester.widget<Text>(find.text('Portions'));
      expect(portionsLabel.maxLines, 1);
      expect(portionsLabel.softWrap, isFalse);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Step 4 of 5 · Review'), findsOneWidget);
      await tester.tap(find.text('Save now, fix later'));
      await tester.pumpAndSettle();
      expect(find.text('Step 5 of 5 · Cover'), findsOneWidget);
      expect(store.recipes, isEmpty);

      await tester.tap(find.text('Save recipe'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Recipe Details '), findsOneWidget);
      expect(store.recipes.single.title, 'Test pancakes');
      expect(collectionStore.collections.single.recipeIds, [
        store.recipes.single.id,
      ]);
      expect(container.read(recipeDraftProvider).title, isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Start add flow'), findsOneWidget);
      expect(find.byType(RecipeManualWizardScreen), findsNothing);
    },
  );

  testWidgets('duplicate title offers existing recipe before saving a copy', (
    tester,
  ) async {
    final store = _MemoryRecipeStore([
      const Recipe(id: 'existing-id', title: 'Test pancakes'),
    ]);
    final container = ProviderContainer(
      overrides: [recipeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    container
        .read(recipeDraftProvider.notifier)
        .start(const RecipeDraft(title: 'Test pancakes'));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: const RecipeManualWizardScreen(),
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) =>
                Scaffold(body: Text('Recipe Details ${settings.arguments}')),
          ),
        ),
      ),
    );
    await _advanceToCover(tester);
    await tester.tap(find.text('Save recipe'));
    await tester.pumpAndSettle();
    expect(find.text('You already saved this'), findsOneWidget);
    await tester.tap(find.text('Open saved recipe'));
    await tester.pumpAndSettle();
    expect(find.text('Recipe Details existing-id'), findsOneWidget);
    expect(store.recipes, hasLength(1));
  });

  testWidgets('link import draft reaches wizard step one with source URL', (
    tester,
  ) async {
    await _openWizardWithDraft(
      tester,
      RecipeDraft.fromRecipe(
        const Recipe(
          id: 'imported',
          title: 'Lemon rice',
          ingredients: ['1 cup rice'],
          sourceUrl: 'https://example.com/rice',
        ),
      ),
    );
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
    expect(find.text('Lemon rice'), findsOneWidget);
    expect(find.text('rice'), findsOneWidget);
  });

  testWidgets('scan OCR draft reaches wizard step one', (tester) async {
    await _openWizardWithDraft(
      tester,
      recipeDraftFromText(
        'Tomato soup\nIngredients:\n3 tomatoes\nMethod:\nSimmer gently',
      ),
    );
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
    expect(find.text('Tomato soup'), findsOneWidget);
    expect(find.text('tomatoes'), findsOneWidget);
  });

  testWidgets('screenshot OCR draft reaches wizard step one', (tester) async {
    await _openWizardWithDraft(
      tester,
      recipeDraftFromText(
        'Apple cake\nIngredients:\n2 apples\nMethod:\nBake until golden',
      ),
    );
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
    expect(find.text('Apple cake'), findsOneWidget);
    expect(find.text('apples'), findsOneWidget);
  });

  testWidgets('method timer can be added and removed without an exception', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(recipeDraftProvider.notifier)
        .start(const RecipeDraft(title: 'Timer test'));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RecipeManualWizardScreen()),
      ),
    );
    await tester.tap(find.text('Next: method'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add timer'));
    await tester.pumpAndSettle();
    expect(find.text('Add a timer'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '5');
    await tester.tap(find.text('Save timer'));
    await tester.pumpAndSettle();
    expect(find.text('5 min timer'), findsOneWidget);
    await tester.tap(find.text('5 min timer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove timer'));
    await tester.pumpAndSettle();
    expect(find.text('Add timer'), findsOneWidget);
  });

  testWidgets('adding a missing ingredient amount closes cleanly', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(recipeDraftProvider.notifier)
        .start(
          const RecipeDraft(
            title: 'Amount test',
            ingredients: [RecipeIngredientDraft(name: 'Milk')],
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RecipeManualWizardScreen()),
      ),
    );
    await tester.tap(find.text('Next: method'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next: yield'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set the milk amount'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '200 g');
    await tester.tap(find.text('Save amount'));
    await tester.pumpAndSettle();
    expect(find.text('Step 5 of 5 · Cover'), findsOneWidget);
  });

  testWidgets('camera permission uses centered content and back navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CameraPermissionScreen()));
    final title = tester.widget<Text>(
      find.text('Scan recipes with your camera'),
    );
    expect(title.textAlign, TextAlign.center);
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.text('Not now'), findsNothing);
  });
}

Future<void> _advanceToCover(WidgetTester tester) async {
  await tester.tap(find.text('Next: method'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next: yield'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save now, fix later'));
  await tester.pumpAndSettle();
}

Future<void> _openWizardWithDraft(
  WidgetTester tester,
  RecipeDraft draft,
) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.read(recipeDraftProvider.notifier).start(draft);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).pushNamed('/recipe/new'),
              child: const Text('Continue import'),
            ),
          ),
        ),
        routes: {'/recipe/new': (_) => const RecipeManualWizardScreen()},
      ),
    ),
  );
  await tester.tap(find.text('Continue import'));
  await tester.pumpAndSettle();
}

class _MemoryRecipeStore implements RecipeStore {
  _MemoryRecipeStore([List<Recipe>? initial]) : recipes = initial ?? [];
  final List<Recipe> recipes;

  @override
  Future<List<Recipe>> read() async => List.of(recipes);

  @override
  Future<void> save(Recipe recipe) async => recipes.add(recipe);

  @override
  Future<void> delete(String recipeId) async =>
      recipes.removeWhere((recipe) => recipe.id == recipeId);
}

class _MemoryCollectionStore implements CollectionStore {
  _MemoryCollectionStore(this.collections);
  List<CollectionRecord> collections;

  @override
  Future<List<CollectionRecord>> read() async => collections
      .map(
        (collection) =>
            collection.copyWith(recipeIds: [...collection.recipeIds]),
      )
      .toList();

  @override
  Future<void> write(List<CollectionRecord> value) async {
    collections = value
        .map(
          (collection) =>
              collection.copyWith(recipeIds: [...collection.recipeIds]),
        )
        .toList();
  }
}
