import 'package:crave/features/cookbook/application/recipes_provider.dart';
import 'package:crave/features/cookbook/data/recipe_json_codec.dart';
import 'package:crave/features/cookbook/data/recipe_store.dart';
import 'package:crave/features/cookbook/domain/recipe.dart';
import 'package:crave/features/cookbook/presentation/screens/cookbook_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore implements RecipeStore {
  _MemoryStore(this.recipes);
  List<Recipe> recipes;

  @override
  Future<List<Recipe>> read() async => List.of(recipes);

  @override
  Future<void> save(Recipe recipe) async {
    recipes = [
      for (final r in recipes)
        if (r.id == recipe.id) recipe else r,
    ];
  }

  @override
  Future<void> delete(String recipeId) async =>
      recipes = recipes.where((r) => r.id != recipeId).toList();
}

Future<_MemoryStore> _pumpHome(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(786, 1704);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final store = _MemoryStore(const [
    Recipe(id: 'a', title: 'Lemon Rice', category: 'Lunch', ingredients: ['x']),
    Recipe(id: 'b', title: 'Sourdough Loaf', category: 'Baking'),
    Recipe(id: 'c', title: 'Pan-fried Paneer', category: 'Dinner'),
  ]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [recipeStoreProvider.overrideWithValue(store)],
      child: const MaterialApp(home: Scaffold(body: CookbookHomeScreen())),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Finder _row(String title) => find.byKey(
  ValueKey(
    'swipe-${{'Lemon Rice': 'a', 'Sourdough Loaf': 'b', 'Pan-fried Paneer': 'c'}[title]}',
  ),
);

void main() {
  test('favourite and deleted date survive saving and loading', () {
    final recipe = const Recipe(
      id: 'a',
      title: 'A',
    ).withFavourite(true).deletedOn(DateTime.utc(2026, 12, 2, 10));
    final back = RecipeJsonCodec.fromJson(RecipeJsonCodec.toJson(recipe));
    expect(back.isFavourite, isTrue);
    expect(back.deletedAt, DateTime.utc(2026, 12, 2, 10));
    final old = RecipeJsonCodec.fromJson({
      'id': 'o',
      'title': 'Old',
      'ingredients': <String>[],
    });
    expect(old.isFavourite, isFalse);
    expect(old.deletedAt, isNull);
  });

  testWidgets('swipe left deletes with Undo, Undo brings it back', (
    tester,
  ) async {
    final store = await _pumpHome(tester);
    await tester.scrollUntilVisible(
      _row('Sourdough Loaf'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(_row('Sourdough Loaf'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(_row('Sourdough Loaf'), findsNothing);
    expect(store.recipes.firstWhere((r) => r.id == 'b').deletedAt, isNotNull);
    expect(find.text('Moved to Recently Deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.recipes.firstWhere((r) => r.id == 'b').deletedAt, isNull);
    expect(_row('Sourdough Loaf'), findsOneWidget);
  });

  testWidgets('swipe right hearts the recipe and the row stays', (
    tester,
  ) async {
    final store = await _pumpHome(tester);
    await tester.scrollUntilVisible(
      _row('Sourdough Loaf'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(_row('Sourdough Loaf'), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(_row('Sourdough Loaf'), findsOneWidget);
    expect(store.recipes.firstWhere((r) => r.id == 'b').isFavourite, isTrue);
    expect(
      find.byWidgetPredicate(
        (w) => w is Icon && w.icon == Icons.favorite && w.size == 18,
      ),
      findsOneWidget,
    );
  });

  testWidgets('long press offers favourite, add to collection and delete', (
    tester,
  ) async {
    final store = await _pumpHome(tester);
    await tester.scrollUntilVisible(
      _row('Pan-fried Paneer'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.longPress(_row('Pan-fried Paneer'));
    await tester.pumpAndSettle();
    expect(find.text('Favourite'), findsOneWidget);
    expect(find.text('Add to collection'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.recipes.firstWhere((r) => r.id == 'c').deletedAt, isNotNull);
    expect(find.text('Moved to Recently Deleted'), findsOneWidget);
  });
}
