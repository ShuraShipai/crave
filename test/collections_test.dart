import 'package:crave/features/collections/presentation/screens/collection_detail_screen.dart';
import 'package:crave/features/collections/presentation/screens/collections_screen.dart';
import 'package:crave/features/cookbook/application/recipes_provider.dart'
    as cookbook;
import 'package:crave/features/cookbook/data/recipe_store.dart' as cookbook;
import 'package:crave/features/cookbook/domain/recipe.dart' as cookbook;
import 'package:crave/features/collections/presentation/widgets/add_recipe_to_collections_sheet.dart';
import 'package:crave/features/collections/presentation/widgets/collection_card.dart';
import 'package:crave/features/collections/presentation/widgets/new_collection_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TestCollectionsController extends CollectionsController {
  TestCollectionsController(this.initial);
  final List<CollectionRecord> initial;

  @override
  List<CollectionRecord> build() => initial;

  @override
  bool get isLoaded => true;
}

Widget testApp(Widget child, {List<CollectionRecord>? collections}) =>
    ProviderScope(
      overrides: [
        collectionsProvider.overrideWith(
          () => TestCollectionsController(collections ?? _defaultCollections),
        ),
        collectionStoreProvider.overrideWithValue(_MemoryCollectionStore()),
        cookbook.recipesProvider.overrideWith(
          (ref) async => const [
            cookbook.Recipe(id: 'pancakes', title: 'Chocolate Pancakes'),
            cookbook.Recipe(id: 'rice', title: 'Lemon Rice'),
          ],
        ),
      ],
      child: MaterialApp(home: child),
    );

void main() {
  testWidgets('grid shows both collections and their recipe counts', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const CollectionsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Sunday brunch'), findsOneWidget);
    expect(find.text('2 recipes'), findsOneWidget);
    expect(find.text('Mum’s recipes'), findsOneWidget);
    expect(find.text('1 recipe'), findsOneWidget);
  });

  testWidgets('create trims name and disables Create while empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(const CollectionsScreen(), collections: const []),
    );
    await tester.tap(find.byTooltip('New collection'));
    await tester.pumpAndSettle();
    final create = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Create'),
    );
    expect(create.onPressed, isNull);
    await tester.enterText(find.byType(TextField), '  Weeknight meals  ');
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Create'))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Weeknight meals'), findsOneWidget);
    expect(find.text('  Weeknight meals  '), findsNothing);
  });

  testWidgets('rename and delete collection from options menu', (tester) async {
    await tester.pumpWidget(
      testApp(const CollectionDetailScreen(collectionId: 'brunch')),
    );
    await tester.tap(find.byTooltip('Collection options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Family favourites');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Family favourites'), findsOneWidget);

    await tester.tap(find.byTooltip('Collection options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete collection').last);
    await tester.pumpAndSettle();
    expect(find.text('Family favourites'), findsNothing);
  });

  testWidgets('add recipe through plus picker', (tester) async {
    await tester.pumpWidget(
      testApp(
        const CollectionDetailScreen(collectionId: 'one'),
        collections: const [
          CollectionRecord(
            id: 'one',
            name: 'One recipe',
            recipeIds: ['pancakes'],
          ),
        ],
      ),
    );
    await tester.tap(find.byTooltip('Add recipe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lemon Rice').last);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('2 recipes'), findsOneWidget);
  });

  testWidgets('shows empty collection state', (tester) async {
    await tester.pumpWidget(
      testApp(
        const CollectionDetailScreen(collectionId: 'empty'),
        collections: const [
          CollectionRecord(id: 'empty', name: 'Empty collection'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No recipes here yet'), findsOneWidget);
    expect(find.text('Add recipes from your cookbook.'), findsOneWidget);
  });

  testWidgets('stale recipe IDs are ignored in collection details and counts', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const CollectionDetailScreen(collectionId: 'stale'),
        collections: const [
          CollectionRecord(
            id: 'stale',
            name: 'Old collection',
            recipeIds: ['deleted-recipe-id'],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 recipes'), findsOneWidget);
    expect(find.text('No recipes here yet'), findsOneWidget);
  });

  test('adding one recipe twice keeps only one stored ID', () async {
    final store = _PersistedCollectionStore();
    final container = _newContainer(
      store,
      _PersistedRecipeStore(const [
        cookbook.Recipe(id: 'recipe-1', title: 'Pancakes'),
      ]),
    );
    addTearDown(container.dispose);
    final controller = container.read(collectionsProvider.notifier);
    final collection = await controller.create('Breakfast');
    await controller.addRecipe(collection!.id, 'recipe-1');
    await controller.addRecipe(collection.id, 'recipe-1');
    expect(store.collections.single.recipeIds, ['recipe-1']);
  });

  testWidgets(
    'collection creation, multi-add, detail and provider restart persist',
    (tester) async {
      final persistedCollections = _PersistedCollectionStore();
      final persistedRecipes = _PersistedRecipeStore([
        const cookbook.Recipe(id: 'recipe-1', title: 'Pancakes'),
        const cookbook.Recipe(id: 'recipe-2', title: 'Lemon rice'),
      ]);
      late ProviderContainer container;
      container = _newContainer(persistedCollections, persistedRecipes);
      addTearDown(() => container.dispose());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const CollectionsScreen(),
            onGenerateRoute: (settings) {
              if (settings.name == '/collection') {
                return MaterialPageRoute<void>(
                  builder: (_) => CollectionDetailScreen(
                    collectionId: settings.arguments as String,
                  ),
                );
              }
              return null;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New collection'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Sunday brunch');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
      await tester.pumpAndSettle();
      expect(persistedCollections.collections, hasLength(1));
      expect(find.byType(NewCollectionSheet), findsNothing);
      expect(find.byType(CollectionCard), findsOneWidget);

      await tester.tap(find.byType(CollectionCard));
      await tester.pumpAndSettle();
      expect(find.byType(CollectionDetailScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Add recipe'));
      await tester.pumpAndSettle();
      expect(find.text('Pancakes'), findsOneWidget);
      await tester.tap(find.text('Pancakes'));
      await tester.tap(find.text('Lemon rice'));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Pancakes'), findsOneWidget);
      expect(find.text('Lemon rice'), findsOneWidget);
      expect(find.text('2 recipes'), findsOneWidget);
      expect(persistedCollections.collections.single.recipeIds, [
        'recipe-1',
        'recipe-2',
      ]);
      final savedCollectionId = persistedCollections.collections.single.id;

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      container = _newContainer(persistedCollections, persistedRecipes);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: CollectionDetailScreen(collectionId: savedCollectionId),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sunday brunch'), findsOneWidget);
      expect(find.text('Pancakes'), findsOneWidget);
      expect(find.text('Lemon rice'), findsOneWidget);
      expect(find.text('2 recipes'), findsOneWidget);
    },
  );

  testWidgets(
    'recipe collection picker creates and immediately fills a collection',
    (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(1179, 2556);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final collectionsStore = _PersistedCollectionStore();
      final recipesStore = _PersistedRecipeStore([
        const cookbook.Recipe(id: 'recipe-1', title: 'Pancakes'),
      ]);
      final container = _newContainer(collectionsStore, recipesStore);
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () =>
                      showRecipeLongPressMenu(context, ref, 'recipe-1'),
                  child: const Text('Add to collections'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add to collections'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to collection'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New collection'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Family recipes');
      await tester.pump();
      expect(find.text('Family recipes'), findsOneWidget);
      final nameFieldRect = tester.getRect(find.byType(TextField));
      final doneRect = tester.getRect(
        find.widgetWithText(FilledButton, 'Done'),
      );
      expect(nameFieldRect.bottom, lessThanOrEqualTo(doneRect.top));
      expect(doneRect.bottom, lessThanOrEqualTo(852 - 300));
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Done'))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();
      expect(collectionsStore.collections.single.name, 'Family recipes');
      expect(collectionsStore.collections.single.recipeIds, ['recipe-1']);
    },
  );

  testWidgets(
    'a recipe category never links a recipe to a collection by name',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final collectionsStore = _PersistedCollectionStore([
        const CollectionRecord(id: 'moms', name: "Mom's recipes"),
      ]);
      final recipesStore = _PersistedRecipeStore([
        const cookbook.Recipe(
          id: 'recipe-1',
          title: 'Mutton tikka',
          category: "Mom's recipes",
        ),
      ]);
      final container = _newContainer(collectionsStore, recipesStore);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: CollectionDetailScreen(collectionId: 'moms'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mutton tikka'), findsNothing);
      expect(collectionsStore.collections.single.recipeIds, isEmpty);
    },
  );

  test('creating a collection never adds recipes by matching names', () async {
    final collectionsStore = _PersistedCollectionStore();
    final recipesStore = _PersistedRecipeStore([
      const cookbook.Recipe(
        id: 'recipe-1',
        title: 'Mutton tikka',
        category: 'Sunday brunch',
      ),
    ]);
    final container = _newContainer(collectionsStore, recipesStore);
    addTearDown(container.dispose);

    final created = await container
        .read(collectionsProvider.notifier)
        .create('Sunday brunch');
    expect(created!.recipeIds, isEmpty);
    expect(collectionsStore.collections.single.recipeIds, isEmpty);
  });

  test('stored recipe ids are kept exactly as saved', () async {
    final collectionsStore = _PersistedCollectionStore([
      const CollectionRecord(id: 'a', name: 'A', recipeIds: ['r1', 'r2']),
    ]);
    final container = _newContainer(
      collectionsStore,
      _PersistedRecipeStore(const []),
    );
    addTearDown(container.dispose);
    final controller = container.read(collectionsProvider.notifier);
    await controller.ensureLoaded();
    expect(container.read(collectionsProvider).single.recipeIds, ['r1', 'r2']);
  });
}

const _defaultCollections = [
  CollectionRecord(
    id: 'brunch',
    name: 'Sunday brunch',
    recipeIds: ['pancakes', 'rice'],
  ),
  CollectionRecord(id: 'mum', name: 'Mum’s recipes', recipeIds: ['pancakes']),
];

class _MemoryCollectionStore implements CollectionStore {
  List<CollectionRecord> collections = [];
  @override
  Future<List<CollectionRecord>> read() async => collections;
  @override
  Future<void> write(List<CollectionRecord> value) async => collections = value;
}

ProviderContainer _newContainer(
  CollectionStore collectionStore,
  cookbook.RecipeStore recipeStore,
) => ProviderContainer(
  overrides: [
    collectionStoreProvider.overrideWithValue(collectionStore),
    cookbook.recipeStoreProvider.overrideWithValue(recipeStore),
  ],
);

class _PersistedCollectionStore implements CollectionStore {
  _PersistedCollectionStore([this.collections = const []]);
  List<CollectionRecord> collections;

  @override
  Future<List<CollectionRecord>> read() async => collections
      .map(
        (item) => CollectionRecord(
          id: item.id,
          name: item.name,
          recipeIds: [...item.recipeIds],
        ),
      )
      .toList();

  @override
  Future<void> write(List<CollectionRecord> value) async {
    collections = value
        .map(
          (item) => CollectionRecord(
            id: item.id,
            name: item.name,
            recipeIds: [...item.recipeIds],
          ),
        )
        .toList();
  }
}

class _PersistedRecipeStore implements cookbook.RecipeStore {
  _PersistedRecipeStore(this.recipes);
  final List<cookbook.Recipe> recipes;

  @override
  Future<List<cookbook.Recipe>> read() async => List.of(recipes);

  @override
  Future<void> save(cookbook.Recipe recipe) async => recipes.add(recipe);

  @override
  Future<void> delete(String recipeId) async =>
      recipes.removeWhere((recipe) => recipe.id == recipeId);
}
