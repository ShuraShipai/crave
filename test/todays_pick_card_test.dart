import 'dart:io';

import 'package:crave/features/cookbook/domain/recipe.dart';
import 'package:crave/features/cookbook/presentation/widgets/todays_pick_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _card(Recipe recipe) => MaterialApp(
  home: Scaffold(
    body: TodaysPickCard(recipe: recipe, onTap: () {}, onShuffle: () {}),
  ),
);

void main() {
  testWidgets('pick card shows the recipe photo and falls back to the icon', (
    tester,
  ) async {
    final file = File('${Directory.systemTemp.path}/pick_card_missing.jpg');
    await tester.pumpWidget(
      _card(Recipe(id: '1', title: 'Cookies', imagePath: file.path)),
    );
    expect(find.byType(Image), findsOneWidget);
    await tester.pumpWidget(_card(Recipe(id: '2', title: 'Plain')));
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
  });

  testWidgets('one portion is not plural', (tester) async {
    await tester.pumpWidget(
      _card(Recipe(id: '1', title: 'A', durationMinutes: 25, portions: 1)),
    );
    expect(find.text('25 min · 1 portion'), findsOneWidget);
    await tester.pumpWidget(_card(Recipe(id: '2', title: 'B', portions: 2)));
    expect(find.text('2 portions'), findsOneWidget);
  });
}
