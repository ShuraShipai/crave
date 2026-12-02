import '../domain/recipe_draft.dart';
import '../domain/recipe_ingredient_draft.dart';
import '../domain/recipe_method_draft.dart';

class RecipeTextDraft {
  const RecipeTextDraft({
    required this.title,
    required this.ingredients,
    required this.method,
    required this.usedFallback,
  });

  final String title;
  final String ingredients;
  final String method;
  final bool usedFallback;
}

RecipeTextDraft parseRecipeText(String source) {
  final lines = source
      .replaceAll('\r\n', '\n')
      .split('\n')
      .map((line) => line.trim())
      .toList();
  while (lines.isNotEmpty && lines.first.isEmpty) {
    lines.removeAt(0);
  }
  while (lines.isNotEmpty && lines.last.isEmpty) {
    lines.removeLast();
  }

  if (lines.isEmpty) {
    return const RecipeTextDraft(
      title: '',
      ingredients: '',
      method: '',
      usedFallback: false,
    );
  }

  final firstLineIsSection =
      _isIngredientHeading(lines.first) ||
      _isMethodHeading(lines.first) ||
      _looksLikeStep(lines.first);
  var title = firstLineIsSection ? '' : lines.first;
  final titleHeading = RegExp(
    r'^(recipe\s*:|title\s*:)\s*',
    caseSensitive: false,
  );
  if (titleHeading.hasMatch(title)) {
    title = title.replaceFirst(titleHeading, '').trim();
  }
  if (!_looksLikeTitle(title)) title = '';
  final content = firstLineIsSection ? lines : lines.skip(1).toList();
  final ingredientIndex = content.indexWhere(_isIngredientHeading);
  final methodIndex = content.indexWhere(_isMethodHeading);

  if (ingredientIndex >= 0 || methodIndex >= 0) {
    final ingredientStart = ingredientIndex >= 0 ? ingredientIndex + 1 : 0;
    final methodStart = methodIndex >= 0 ? methodIndex + 1 : content.length;
    final ingredientEnd = methodIndex > ingredientStart
        ? methodIndex
        : content.length;
    final ingredientLines = ingredientIndex >= 0 || methodIndex >= 0
        ? content
              .skip(ingredientStart)
              .take(ingredientEnd - ingredientStart)
              .where((line) => !_isRecipeMetadataLine(line))
              .toList()
        : const <String>[];
    final methodLines = methodIndex >= 0
        ? content
              .skip(methodStart)
              .where((line) => !_isRecipeMetadataLine(line))
              .toList()
        : const <String>[];
    return RecipeTextDraft(
      title: title,
      ingredients: ingredientLines.where((line) => line.isNotEmpty).join('\n'),
      method: methodLines.where((line) => line.isNotEmpty).join('\n'),
      usedFallback: false,
    );
  }

  final firstStep = content.indexWhere(
    (line) => _looksLikeStep(line) && !_looksLikeIngredientLine(line),
  );
  if (firstStep >= 0) {
    final beforeSteps = content.take(firstStep).toList();
    final ingredientLines = content
        .take(firstStep)
        .where((line) => line.isNotEmpty && !_isRecipeMetadataLine(line))
        .toList();
    return RecipeTextDraft(
      title: title,
      ingredients: ingredientLines.join('\n'),
      method: content
          .skip(firstStep)
          .where((line) => line.isNotEmpty && !_isRecipeMetadataLine(line))
          .join('\n'),
      usedFallback:
          beforeSteps.isNotEmpty && !beforeSteps.any(_looksLikeIngredientLine),
    );
  }

  final ingredientLines = content.where(_looksLikeIngredientLine).toList();
  if (ingredientLines.isNotEmpty) {
    return RecipeTextDraft(
      title: title,
      ingredients: ingredientLines.join('\n'),
      method: content
          .where(
            (line) =>
                line.isNotEmpty &&
                !_looksLikeIngredientLine(line) &&
                !_isRecipeMetadataLine(line),
          )
          .join('\n'),
      usedFallback: false,
    );
  }

  // Keep unclassified clipboard/OCR text editable instead of silently dropping it.
  return RecipeTextDraft(
    title: title,
    ingredients: '',
    method: content
        .where((line) => line.isNotEmpty && !_isRecipeMetadataLine(line))
        .join('\n'),
    usedFallback: content.isNotEmpty,
  );
}

RecipeDraft recipeDraftFromText(String source, {String? sourceUrl}) {
  final parsed = parseRecipeText(source);
  final couldNotClassify =
      parsed.usedFallback &&
      parsed.ingredients.isEmpty &&
      parsed.method.isNotEmpty;
  int? metadataInt(RegExp expression) =>
      int.tryParse(expression.firstMatch(source)?.group(1) ?? '');
  final duration = metadataInt(
    RegExp(
      r'\b(?:total\s+time|cook(?:ing)?\s+time|prep(?:aration)?\s+time|time)\s*:?\s*(\d+)\s*(?:min|minutes?)',
      caseSensitive: false,
    ),
  );
  final portions = metadataInt(
    RegExp(
      r'\b(?:serves?|servings?|makes?)\s*:?\s*(\d+)\b',
      caseSensitive: false,
    ),
  );
  return RecipeDraft(
    title: couldNotClassify ? '' : parsed.title,
    durationMinutes: duration,
    portions: portions,
    sourceUrl: sourceUrl,
    rawText: source,
    ingredients: parsed.ingredients
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map(_parseIngredientDraft)
        .toList(),
    method: (couldNotClassify ? '' : parsed.method)
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map(
          (line) => line.trim().replaceFirst(
            RegExp(r'^(?:step\s*)?\d+[.)\-:]\s*', caseSensitive: false),
            '',
          ),
        )
        .map((line) => RecipeMethodDraft(text: line))
        .toList(),
  );
}

RecipeIngredientDraft _parseIngredientDraft(String source) {
  final line = source.trim().replaceFirst(
    RegExp(r'^\s*(?:[-•*]|\d+[.)])\s*'),
    '',
  );
  final match = RegExp(
    r'^((?:\d+\s+)?\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?|[½¼¾⅓⅔])\s*(g|kg|mg|ml|l|tsp|tbsp|cups?|oz|lb|pinch|cloves?)?\s+(.+)$',
    caseSensitive: false,
  ).firstMatch(line);
  if (match == null) return RecipeIngredientDraft(name: line);
  return RecipeIngredientDraft(
    amount: match.group(1) ?? '',
    unit: match.group(2) ?? '',
    name: match.group(3)?.trim() ?? '',
  );
}

bool _isIngredientHeading(String line) => RegExp(
  r'^(ingredients?|what you.?ll need)\s*:?$',
  caseSensitive: false,
).hasMatch(line);

bool _isMethodHeading(String line) => RegExp(
  r'^(method|directions?|instructions?|preparation|steps?)\s*:?$',
  caseSensitive: false,
).hasMatch(line);

bool _looksLikeStep(String line) =>
    RegExp(r'^(step\s*)?\d+[.)\-:]\s+', caseSensitive: false).hasMatch(line);

bool _looksLikeIngredientLine(String line) => RegExp(
  r'^\s*(?:[-•*]\s*)?(?:\d+[.)]\s*)?(?:\d+\s+)?\d+(?:[.,]\d+)?(?:\s*/\s*\d+)?\s*(?:g|kg|mg|ml|l|tsp|tbsp|cups?|oz|lb|pinch|cloves?)?\s+\S+',
  caseSensitive: false,
).hasMatch(line);

bool _isRecipeMetadataLine(String line) => RegExp(
  r'^\s*(?:serves?|servings?|makes?|yield|prep(?:aration)?\s*time|cook(?:ing)?\s*time|total\s*time)\b',
  caseSensitive: false,
).hasMatch(line);

/// A first line is only a recipe name if it reads like one. Greetings
/// ("Hey guys...") and whole sentences from video descriptions are not.
bool _looksLikeTitle(String line) {
  if (line.isEmpty) return true;
  if (RegExp(
    r'^(hey|hi|hello|welcome|good (morning|evening))\b',
    caseSensitive: false,
  ).hasMatch(line)) {
    return false;
  }
  final words = line.split(RegExp(r'\s+')).length;
  return words <= 12 && !RegExp(r'[.!?]$').hasMatch(line);
}
