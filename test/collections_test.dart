import 'package:crave/features/collections/presentation/screens/collection_detail_screen.dart';
import 'package:crave/features/collections/presentation/screens/collections_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TestCollectionsController extends CollectionsController {
  TestCollectionsController(this.initial);
  final List<CollectionRecord> initial;

  @override
  List<CollectionRecord> build() => initial;
}

Widget testApp(Widget child, {List<CollectionRecord>? collections}) =>
    ProviderScope(
      overrides: [
        if (collections != null)
          collectionsProvider.overrideWith(
            () => TestCollectionsController(collections),
          ),
      ],
      child: MaterialApp(home: child),
    );

void main() {
  testWidgets('grid shows both collections and their recipe counts', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const CollectionsScreen()));
    expect(find.text('Sunday brunch'), findsOneWidget);
    expect(find.text('6 recipes'), findsOneWidget);
    expect(find.text('Mum’s recipes'), findsOneWidget);
    expect(find.text('4 recipes'), findsOneWidget);
  });

  testWidgets('create trims name and disables Create while empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(const CollectionsScreen(), collections: const []),
    );
    await tester.tap(find.byTooltip('New collection'));
    await tester.pumpAndSettle();
    final create = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Create'),
    );
    expect(create.onPressed, isNull);
    await tester.enterText(find.byType(TextField), '  Weeknight meals  ');
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Create'))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Weeknight meals'), findsOneWidget);
    expect(find.text('  Weeknight meals  '), findsNothing);
  });

  testWidgets('rename and delete collection from options menu', (tester) async {
    await tester.pumpWidget(
      testApp(const CollectionDetailScreen(collectionId: 'brunch')),
    );
    await tester.tap(find.byTooltip('Collection options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Family favourites');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Family favourites'), findsOneWidget);

    await tester.tap(find.byTooltip('Collection options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete collection').last);
    await tester.pumpAndSettle();
    expect(find.text('Family favourites'), findsNothing);
  });

  testWidgets('add recipe through plus picker', (tester) async {
    await tester.pumpWidget(
      testApp(
        const CollectionDetailScreen(collectionId: 'one'),
        collections: const [
          CollectionRecord(
            id: 'one',
            name: 'One recipe',
            recipeIds: ['pancakes'],
          ),
        ],
      ),
    );
    await tester.tap(find.byTooltip('Add recipe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lemon Rice').last);
    await tester.pumpAndSettle();
    expect(find.text('2 recipes'), findsOneWidget);
  });

  testWidgets('shows empty collection state', (tester) async {
    await tester.pumpWidget(
      testApp(
        const CollectionDetailScreen(collectionId: 'empty'),
        collections: const [
          CollectionRecord(id: 'empty', name: 'Empty collection'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No recipes here yet'), findsOneWidget);
    expect(find.text('Add recipes from your cookbook.'), findsOneWidget);
  });
}
