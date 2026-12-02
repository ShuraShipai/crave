import '../domain/recipe.dart';

abstract interface class RecipeStore {
  Future<List<Recipe>> read();
  Future<void> save(Recipe recipe);
  Future<void> delete(String recipeId);
}
