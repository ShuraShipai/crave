import 'dart:math';

import 'recipe.dart';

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
