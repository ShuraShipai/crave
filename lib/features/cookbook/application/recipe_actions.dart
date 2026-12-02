import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/recipe.dart';
import 'recipes_provider.dart';

/// The things you can do to one recipe from a list: heart it, move it to
/// Recently Deleted, bring it back.
class RecipeActions {
  RecipeActions(this._ref);

  final Ref _ref;

  Future<Recipe?> _find(String id) async {
    final all = await _ref.read(recipeStoreProvider).read();
    for (final recipe in all) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  Future<void> _write(Recipe recipe) async {
    await _ref.read(recipeStoreProvider).save(recipe);
    _ref.invalidate(recipesProvider);
  }

  Future<void> toggleFavourite(String id) async {
    final recipe = await _find(id);
    if (recipe == null) return;
    await _write(recipe.withFavourite(!recipe.isFavourite));
  }

  Future<void> moveToRecentlyDeleted(String id) async {
    final recipe = await _find(id);
    if (recipe == null) return;
    await _write(recipe.deletedOn(DateTime.now()));
  }

  Future<void> restore(String id) async {
    final recipe = await _find(id);
    if (recipe == null) return;
    await _write(recipe.restored());
  }
}

final recipeActionsProvider = Provider<RecipeActions>(RecipeActions.new);
