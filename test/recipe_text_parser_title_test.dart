import 'package:crave/features/cookbook/application/recipe_text_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a description sentence is not used as the recipe name', () {
    final draft = parseRecipeText(
      "No other cookie or treat beats Chocolate Chip Cookies. They're gooey "
      'on the inside but crunchy on the outside!\n'
      'Ingredients\n1/2 cup white sugar\n1 egg\nMethod\n1. Mix everything.',
    );
    expect(draft.title, isEmpty);
    expect(draft.ingredients, contains('white sugar'));
  });

  test('a greeting is not used as the recipe name', () {
    expect(
      parseRecipeText('Hey\nIngredients\n1 egg\nMethod\n1. Mix.').title,
      '',
    );
  });

  test('a short real name is kept', () {
    expect(
      parseRecipeText(
        'Chocolate Pancakes\nIngredients\n1 egg\nMethod\n1. Mix.',
      ).title,
      'Chocolate Pancakes',
    );
  });
}
