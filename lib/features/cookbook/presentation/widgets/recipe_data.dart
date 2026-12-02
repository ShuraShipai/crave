import 'dart:math';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    this.ingredients = const [],
    this.method = const [],
    this.methodTimersMinutes = const [],
    this.imagePath,
    this.sourceImageUrl,
    this.sourcePublisher,
    this.sourceUrl,
    this.category,
    this.durationMinutes,
    this.portions,
    this.yieldUnit,
  });

  final String id;
  final String title;
  final List<String> ingredients;
  final List<String> method;
  final List<int?> methodTimersMinutes;
  final String? imagePath;
  final String? sourceImageUrl;
  final String? sourcePublisher;
  final String? sourceUrl;
  final String? category;
  final int? durationMinutes;
  final int? portions;
  final String? yieldUnit;
}

class RecipeIngredientDraft {
  const RecipeIngredientDraft({
    this.amount = '',
    this.unit = '',
    this.name = '',
  });
  final String amount;
  final String unit;
  final String name;
}

class RecipeMethodDraft {
  const RecipeMethodDraft({required this.text, this.timerMinutes});
  final String text;
  final int? timerMinutes;
}

class RecipeDraft {
  const RecipeDraft({
    this.title = '',
    this.category = '',
    this.durationMinutes,
    this.ingredients = const [],
    this.method = const [],
    this.portions,
    this.yieldUnit = 'portions',
    this.sourceUrl,
    this.coverImagePath,
    this.sourceImageUrl,
    this.sourcePublisher,
    this.rawText = '',
  });

  final String title;
  final String category;
  final int? durationMinutes;
  final List<RecipeIngredientDraft> ingredients;
  final List<RecipeMethodDraft> method;
  final int? portions;
  final String yieldUnit;
  final String? sourceUrl;
  final String? coverImagePath;
  final String? sourceImageUrl;
  final String? sourcePublisher;
  final String rawText;

  factory RecipeDraft.fromRecipe(Recipe recipe) => RecipeDraft(
    title: recipe.title,
    category: recipe.category ?? '',
    durationMinutes: recipe.durationMinutes,
    ingredients: recipe.ingredients.map(_draftIngredient).toList(),
    method: [
      for (var i = 0; i < recipe.method.length; i++)
        RecipeMethodDraft(
          text: recipe.method[i],
          timerMinutes: i < recipe.methodTimersMinutes.length
              ? recipe.methodTimersMinutes[i]
              : null,
        ),
    ],
    portions: recipe.portions,
    yieldUnit: recipe.yieldUnit ?? 'portions',
    sourceUrl: recipe.sourceUrl,
    sourceImageUrl: recipe.sourceImageUrl,
    sourcePublisher: recipe.sourcePublisher,
  );

  Recipe toRecipe({String? imagePath}) => Recipe(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    title: title.trim(),
    category: category.trim().isEmpty ? null : category.trim(),
    durationMinutes: durationMinutes,
    ingredients: ingredients
        .where((item) => item.name.trim().isNotEmpty)
        .map(
          (item) => [
            item.amount,
            item.unit,
            item.name,
          ].where((part) => part.trim().isNotEmpty).join(' '),
        )
        .toList(),
    method: method
        .map((item) => item.text.trim())
        .where((item) => item.isNotEmpty)
        .toList(),
    methodTimersMinutes: method
        .where((item) => item.text.trim().isNotEmpty)
        .map((item) => item.timerMinutes)
        .toList(),
    portions: portions,
    yieldUnit: portions == null ? null : yieldUnit,
    sourceUrl: sourceUrl,
    imagePath: imagePath ?? coverImagePath,
    sourceImageUrl: sourceImageUrl,
    sourcePublisher: sourcePublisher,
  );
}

RecipeIngredientDraft _draftIngredient(String line) {
  final match = RegExp(
    r'^\s*((?:\d+\s+)?\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?|[½¼¾⅓⅔])\s*(g|kg|mg|ml|l|tsp|tbsp|cups?|oz|lb|pinch|cloves?)?\s+(.+)$',
    caseSensitive: false,
  ).firstMatch(line.trim().replaceFirst(RegExp(r'^[-•*]\s*'), ''));
  if (match == null) return RecipeIngredientDraft(name: line.trim());
  return RecipeIngredientDraft(
    amount: match.group(1) ?? '',
    unit: match.group(2) ?? '',
    name: match.group(3)?.trim() ?? '',
  );
}

final recipesProvider = FutureProvider<List<Recipe>>((ref) async {
  return ref.watch(recipeStoreProvider).read();
});

abstract interface class RecipeStore {
  Future<List<Recipe>> read();
  Future<void> save(Recipe recipe);
  Future<void> delete(String recipeId);
}

final recipeStoreProvider = Provider<RecipeStore>((ref) => LocalRecipeStore());

class LocalRecipeStore implements RecipeStore {
  LocalRecipeStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'crave.recipes';
  final SharedPreferencesAsync _preferences;

  @override
  Future<List<Recipe>> read() async {
    final rows =
        await _preferences.getStringList(storageKey) ?? const <String>[];
    return rows.map((row) {
      final json = jsonDecode(row) as Map<String, dynamic>;
      final category = json['category'] as String?;
      final durationMinutes = json['durationMinutes'] as int?;
      final portions = json['portions'] as int?;
      final isLegacyRecord = json['schemaVersion'] == null;
      // Earlier unversioned records silently received these prototype defaults.
      return Recipe(
        id: json['id'] as String,
        title: json['title'] as String,
        ingredients: (json['ingredients'] as List<dynamic>).cast<String>(),
        method: (json['method'] as List<dynamic>? ?? const []).cast<String>(),
        methodTimersMinutes:
            (json['methodTimersMinutes'] as List<dynamic>?)
                ?.map((value) => value as int?)
                .toList() ??
            const [],
        imagePath: json['imagePath'] as String?,
        sourceImageUrl: json['sourceImageUrl'] as String?,
        sourcePublisher: json['sourcePublisher'] as String?,
        sourceUrl: json['sourceUrl'] as String?,
        category: isLegacyRecord && category == 'Recipe' ? null : category,
        durationMinutes: isLegacyRecord && durationMinutes == 25
            ? null
            : durationMinutes,
        portions: isLegacyRecord && portions == 2 ? null : portions,
        yieldUnit: json['yieldUnit'] as String?,
      );
    }).toList();
  }

  @override
  Future<void> save(Recipe recipe) async {
    final rows =
        await _preferences.getStringList(storageKey) ?? const <String>[];
    final recipeJson = jsonEncode({
      'schemaVersion': 3,
      'id': recipe.id,
      'title': recipe.title,
      'ingredients': recipe.ingredients,
      'method': recipe.method,
      'methodTimersMinutes': recipe.methodTimersMinutes,
      'imagePath': recipe.imagePath,
      'sourceImageUrl': recipe.sourceImageUrl,
      'sourcePublisher': recipe.sourcePublisher,
      'sourceUrl': recipe.sourceUrl,
      'category': recipe.category,
      'durationMinutes': recipe.durationMinutes,
      'portions': recipe.portions,
      'yieldUnit': recipe.yieldUnit,
    });
    await _preferences.setStringList(storageKey, [...rows, recipeJson]);
  }

  @override
  Future<void> delete(String recipeId) async {
    final rows =
        await _preferences.getStringList(storageKey) ?? const <String>[];
    final kept = rows.where((row) {
      final json = jsonDecode(row) as Map<String, dynamic>;
      return json['id'] != recipeId;
    }).toList();
    await _preferences.setStringList(storageKey, kept);
  }
}

Future<void> saveRecipe(Recipe recipe, {RecipeStore? store}) =>
    (store ?? LocalRecipeStore()).save(recipe);

String greetingForHour(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour <= 17) return 'Good afternoon';
  return 'Good evening';
}

Recipe chooseDifferentRecipe(
  List<Recipe> recipes,
  Recipe? previous, {
  Random? random,
}) {
  if (recipes.length < 2 || previous == null) return recipes.first;
  final alternatives = recipes
      .where((recipe) => recipe.id != previous.id)
      .toList();
  return alternatives[(random ?? Random()).nextInt(alternatives.length)];
}

List<Recipe> filterRecipes(List<Recipe> recipes, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return recipes;
  return recipes.where((recipe) {
    return recipe.title.toLowerCase().contains(normalized) ||
        recipe.ingredients.any(
          (ingredient) => ingredient.toLowerCase().contains(normalized),
        );
  }).toList();
}
