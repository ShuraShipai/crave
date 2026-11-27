import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    this.ingredients = const [],
    this.category = 'Recipe',
    this.durationMinutes = 25,
    this.portions = 2,
  });

  final String id;
  final String title;
  final List<String> ingredients;
  final String category;
  final int durationMinutes;
  final int portions;
}

final recipesProvider = FutureProvider<List<Recipe>>((ref) async => const []);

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
