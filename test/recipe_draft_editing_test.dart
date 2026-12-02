import 'package:crave/features/cookbook/domain/recipe.dart';
import 'package:crave/features/cookbook/domain/recipe_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const saved = Recipe(
    id: '42',
    title: 'Pancakes',
    ingredients: ['200 g flour'],
    method: ['Whisk'],
  );

  test('a draft started for editing keeps the saved recipe id', () {
    final draft = RecipeDraft.fromRecipe(saved, forEditing: true);
    expect(draft.toRecipe().id, '42');
  });

  test('an imported draft gets a fresh id, never the importer id', () {
    final draft = RecipeDraft.fromRecipe(saved);
    expect(draft.id, isNull);
    expect(draft.toRecipe().id, isNot('42'));
  });

  test('a blank draft gets a new id each time it becomes a recipe', () {
    const draft = RecipeDraft(title: 'New');
    expect(draft.toRecipe().id, isNotEmpty);
  });
}
