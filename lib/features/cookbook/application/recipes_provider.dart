import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/file_recipe_store.dart';
import '../data/local_recipe_store.dart';
import '../data/recipe_store.dart';
import '../domain/recipe.dart';

final recipesProvider = FutureProvider<List<Recipe>>((ref) async {
  return ref.watch(recipeStoreProvider).read();
});

final recipeStoreProvider = Provider<RecipeStore>(
  (ref) => FileRecipeStore(legacy: LocalRecipeStore()),
);
