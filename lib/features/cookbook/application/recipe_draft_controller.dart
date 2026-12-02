import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';
import 'recipe_text_parser.dart';

final recipeDraftProvider =
    NotifierProvider<RecipeDraftController, RecipeDraft>(
      RecipeDraftController.new,
    );

/// The one place a recipe draft begins.
///
/// Every way of adding a recipe (write it, paste text, paste a link, scan a
/// page, choose a screenshot) ends up calling one of the `startFrom...`
/// methods below. The draft then opens in the same editor, so a recipe that
/// came from a link can be reviewed exactly like one typed by hand.
class RecipeDraftController extends Notifier<RecipeDraft> {
  @override
  RecipeDraft build() => const RecipeDraft();

  /// An empty draft: "Write it yourself", or clearing after save/discard.
  void startBlank() => state = const RecipeDraft();

  /// A draft read from pasted or scanned text.
  void startFromText(String text, {String? sourceUrl}) =>
      state = recipeDraftFromText(text, sourceUrl: sourceUrl);

  /// A draft built from a recipe imported from a web page.
  void startFromRecipe(Recipe recipe) => state = RecipeDraft.fromRecipe(recipe);

  /// A draft of an already saved recipe, for editing it. Saving replaces the
  /// saved recipe (same id) rather than adding a copy.
  void startEditing(Recipe recipe) =>
      state = RecipeDraft.fromRecipe(recipe, forEditing: true);

  /// A draft that only remembers where the recipe came from, for example
  /// when a link could not be read and the user pastes the text instead.
  void startFromUrl(String url) => state = RecipeDraft(sourceUrl: url);

  /// Sets any ready-made draft. Kept for tests; screens use the methods above.
  void start([RecipeDraft draft = const RecipeDraft()]) => state = draft;

  /// Replaces the draft while the user is editing it in the wizard.
  void update(RecipeDraft draft) => state = draft;
}
