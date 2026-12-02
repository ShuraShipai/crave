import 'package:crave/features/cookbook/presentation/widgets/discard_recipe_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('discard sheet answers true to Discard and false to Keep', (
    tester,
  ) async {
    bool? answer;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answer = await showModalBottomSheet<bool>(
              context: context,
              builder: (_) => const DiscardRecipeSheet(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    for (final entry in {'Discard': true, 'Keep editing': false}.entries) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Discard this recipe?'), findsOneWidget);
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(answer, entry.value);
    }
  });
}
