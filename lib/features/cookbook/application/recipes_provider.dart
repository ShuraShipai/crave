import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/file_recipe_store.dart';
import '../data/local_recipe_store.dart';
import '../data/recipe_store.dart';
import '../domain/recipe.dart';

final recipesProvider = FutureProvider<List<Recipe>>((ref) async {
  final all = await ref.watch(recipeStoreProvider).read();
  // Recipes in Recently Deleted stay on disk but never show in the app's lists.
  return [
    for (final recipe in all)
      if (recipe.deletedAt == null) recipe,
  ];
});

final recipeStoreProvider = Provider<RecipeStore>(
  (ref) => FileRecipeStore(legacy: LocalRecipeStore()),
);
