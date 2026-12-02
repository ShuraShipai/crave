import 'package:crave/features/cookbook/application/recipes_provider.dart';
import 'package:crave/features/cookbook/domain/cookbook_greeting.dart';
import 'package:crave/features/cookbook/domain/recipe.dart';
import 'package:crave/features/cookbook/domain/recipe_list_rules.dart';
import 'package:crave/features/cookbook/presentation/widgets/add_recipe_sheet.dart';
import 'package:crave/features/cookbook/presentation/screens/cookbook_home_screen.dart';
import 'package:crave/features/search/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const recipes = [
    Recipe(
      id: 'pancake',
      title: 'Chocolate Pancakes',
      ingredients: ['flour', 'cocoa'],
    ),
    Recipe(id: 'rice', title: 'Lemon Rice', ingredients: ['rice', 'lemon']),
  ];

  test('greeting changes by hour', () {
    expect(greetingForHour(11), 'Good morning');
    expect(greetingForHour(12), 'Good afternoon');
    expect(greetingForHour(17), 'Good afternoon');
    expect(greetingForHour(18), 'Good evening');
  });

  test('shuffle chooses a different recipe', () {
    expect(chooseDifferentRecipe(recipes, recipes.first).id, 'rice');
  });

  test('search matches titles and ingredients without case sensitivity', () {
    expect(filterRecipes(recipes, 'CHOC').map((recipe) => recipe.id), [
      'pancake',
    ]);
    expect(filterRecipes(recipes, 'LEMON').map((recipe) => recipe.id), [
      'rice',
    ]);
  });

  test('recent searches save newest first without duplicates', () async {
    var saved = <String>[];
    final store = RecentSearchStore.forTesting(
      readOverride: () async => saved,
      writeOverride: (value) async => saved = value,
    );
    await store.add('pancakes');
    await store.add('lemon');
    final recent = await store.add('PANCAKES');
    expect(recent, ['PANCAKES', 'lemon']);
  });

  testWidgets('search presents the empty results state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recipesProvider.overrideWith((ref) async => recipes)],
        child: MaterialApp(home: SearchScreen(store: _EmptyRecentStore())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'saffron');
    await tester.pumpAndSettle();
    expect(find.text('No recipes found'), findsOneWidget);
    expect(find.text('0 recipes'), findsOneWidget);
  });

  testWidgets('cookbook greeting uses the injected clock', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recipesProvider.overrideWith((ref) async => recipes)],
        child: MaterialApp(
          home: CookbookHomeScreen(clock: () => DateTime(2026, 1, 1, 7)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good morning'), findsOneWidget);
  });

  testWidgets('empty cookbook: Add another way opens the add recipe sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recipesProvider.overrideWith((ref) async => const [])],
        child: MaterialApp(
          home: CookbookHomeScreen(),
          routes: {
            '/add-recipe': (_) => const Scaffold(
              body: AddRecipeSheet(
                onPasteLink: _noop,
                onScanPage: _noop,
                onChooseScreenshot: _noop,
                onPasteText: _noop,
                onWriteItYourself: _noop,
              ),
            ),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add another way'));
    await tester.pumpAndSettle();
    expect(find.byType(AddRecipeSheet), findsOneWidget);
    expect(find.text('Add a recipe'), findsOneWidget);
  });
}

void _noop() {}

class _EmptyRecentStore extends RecentSearchStore {
  _EmptyRecentStore()
    : super.forTesting(readOverride: _read, writeOverride: _write);

  static Future<List<String>> _read() async => [];
  static Future<void> _write(List<String> values) async {}
  @override
  Future<List<String>> read() async => [];
  @override
  Future<List<String>> add(String query) async => [];
}
