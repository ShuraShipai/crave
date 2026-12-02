import 'recipe.dart';
import 'recipe_ingredient_draft.dart';
import 'recipe_method_draft.dart';

class RecipeDraft {
  const RecipeDraft({
    this.id,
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

  /// Set only when editing a saved recipe. Saving then replaces that recipe
  /// instead of adding a new one.
  final String? id;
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

  /// Pass [forEditing] to keep the recipe's id, so saving updates it in place.
  factory RecipeDraft.fromRecipe(Recipe recipe, {bool forEditing = false}) =>
      RecipeDraft(
        id: forEditing ? recipe.id : null,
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
    id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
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
