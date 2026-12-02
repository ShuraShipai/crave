import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/recipe.dart';
import 'recipe_json_codec.dart';
import 'recipe_store.dart';

/// The original store: every recipe is one JSON string in a shared_preferences
/// list. Kept so existing saved recipes can be read and moved to the file
/// store (see FileRecipeStore). New code should not rely on it.
class LocalRecipeStore implements RecipeStore {
  LocalRecipeStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'crave.recipes';
  final SharedPreferencesAsync _preferences;

  Future<List<String>> _rows() async =>
      await _preferences.getStringList(storageKey) ?? const <String>[];

  @override
  Future<List<Recipe>> read() async {
    final rows = await _rows();
    return rows
        .map(
          (row) => RecipeJsonCodec.fromJson(
            jsonDecode(row) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Adds the recipe, or replaces the saved one with the same id.
  @override
  Future<void> save(Recipe recipe) async {
    final rows = await _rows();
    final recipeJson = jsonEncode(RecipeJsonCodec.toJson(recipe));
    var replaced = false;
    final next = [
      for (final row in rows)
        if (((jsonDecode(row) as Map<String, dynamic>)['id']) == recipe.id)
          () {
            replaced = true;
            return recipeJson;
          }()
        else
          row,
    ];
    if (!replaced) next.add(recipeJson);
    await _preferences.setStringList(storageKey, next);
  }

  @override
  Future<void> delete(String recipeId) async {
    final rows = await _rows();
    final kept = rows.where((row) {
      final json = jsonDecode(row) as Map<String, dynamic>;
      return json['id'] != recipeId;
    }).toList();
    await _preferences.setStringList(storageKey, kept);
  }
}
