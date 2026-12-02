import '../data/file_recipe_store.dart';
import '../data/local_recipe_store.dart';
import '../data/recipe_store.dart';
import '../domain/recipe.dart';

Future<void> saveRecipe(Recipe recipe, {RecipeStore? store}) =>
    (store ?? FileRecipeStore(legacy: LocalRecipeStore())).save(recipe);
