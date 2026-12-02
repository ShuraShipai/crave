import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/recipe.dart';
import 'recipe_store.dart';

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
