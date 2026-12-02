import 'package:crave/app/crave_app.dart';
import 'package:crave/app/onboarding_complete_provider.dart';
import 'package:crave/core/theme/app_theme.dart';
import 'package:crave/features/cookbook/application/saved_links_controller.dart';
import 'package:crave/features/cookbook/data/local_saved_link_store.dart';
import 'package:crave/features/cookbook/presentation/screens/cookbook_home_screen.dart';
import 'package:crave/features/cookbook/presentation/screens/paste_link_screen.dart';
import 'package:crave/features/cookbook/presentation/widgets/recipe_data.dart';
import 'package:crave/features/cookbook/presentation/widgets/add_recipe_sheet.dart';
import 'package:crave/features/cookbook/presentation/widgets/empty_cookbook_illustration.dart';
import 'package:crave/features/collections/presentation/screens/collections_screen.dart';
import 'package:crave/features/launch/presentation/screens/launch_screen.dart';
import 'package:crave/features/launch/presentation/widgets/crave_logo_mark.dart';
import 'package:crave/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeSavedLinkStore savedLinkStore;

  setUp(() {
    savedLinkStore = _FakeSavedLinkStore();
  });

  testWidgets('Crave starts on the launch screen and advances to welcome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 13);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localSavedLinkStoreProvider.overrideWithValue(savedLinkStore),
          onboardingCompletionStoreProvider.overrideWithValue(
            _MemoryOnboardingStore(),
          ),
          collectionStoreProvider.overrideWithValue(_MemoryCollectionStore()),
          recipesProvider.overrideWith((ref) async => const []),
        ],
        child: const CraveApp(),
      ),
    );

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'Crave');
    expect(materialApp.theme, isNotNull);
    expect(materialApp.darkTheme, isNotNull);
    expect(find.byType(LaunchScreen), findsOneWidget);
    expect(find.byType(CraveLogoMark), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(CookbookHomeScreen), findsOneWidget);
    expect(find.byType(EmptyCookbookIllustration), findsOneWidget);
    expect(find.textContaining('Good '), findsOneWidget);
    expect(find.text('Cookbook'), findsNWidgets(2));
    expect(find.text('Collections'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Search recipes or ingredients'), findsOneWidget);
    expect(find.text('Your kitchen is waiting'), findsOneWidget);
    expect(find.text('Add the first recipe you grew up with.'), findsOneWidget);
    expect(find.text('Paste a link'), findsOneWidget);
    expect(find.text('Add another way'), findsOneWidget);

    await tester.tap(find.text('Add another way'));
    await tester.pumpAndSettle();
    expect(find.byType(AddRecipeSheet), findsOneWidget);
    expect(find.text('Scan a page'), findsOneWidget);
    expect(find.text('Write it yourself'), findsOneWidget);
    final scanMethod = tester.widget<InkWell>(
      find.ancestor(
        of: find.text('Scan a page'),
        matching: find.byType(InkWell),
      ),
    );
    expect(scanMethod.onTap, isNotNull);

    await tester.tap(find.text('Paste a link').last);
    await tester.pumpAndSettle();
    expect(find.byType(PasteLinkScreen), findsOneWidget);

    await tester.tap(find.text('Save link only'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a recipe link.'), findsOneWidget);
    expect(savedLinkStore.links, isEmpty);

    await tester.enterText(find.byType(TextFormField), 'ftp://recipes.example');
    await tester.tap(find.text('Save link only'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid http or https link.'), findsOneWidget);
    expect(savedLinkStore.links, isEmpty);

    await tester.enterText(
      find.byType(TextFormField),
      'https://recipes.example/pancakes',
    );
    await tester.tap(find.text('Save link only'));
    await tester.pumpAndSettle();
    expect(savedLinkStore.links, ['https://recipes.example/pancakes']);
    expect(find.byType(CookbookHomeScreen), findsOneWidget);
    expect(find.text('Saved on this device.'), findsOneWidget);

    await tester.tap(find.text('Paste a link'));
    await tester.pumpAndSettle();
    expect(find.byType(PasteLinkScreen), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField),
      'https://recipes.example/pancakes',
    );
    await tester.tap(find.text('Save link only'));
    await tester.pumpAndSettle();
    expect(savedLinkStore.links, ['https://recipes.example/pancakes']);
    expect(find.byType(PasteLinkScreen), findsOneWidget);
  });

  testWidgets('Welcome presents its benefits and activates Get started', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 13);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    var started = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: WelcomeScreen(onGetStarted: () => started = true),
      ),
    );

    expect(find.text('Crave'), findsOneWidget);
    expect(find.text('Every recipe has a place.'), findsOneWidget);
    expect(find.text('Keep every recipe'), findsOneWidget);
    expect(find.text('Scale to any crowd'), findsOneWidget);
    expect(find.text('Cook with ease'), findsOneWidget);
    expect(
      find.text('Your recipes and saved links stay on this device.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Get started'));
    expect(started, isTrue);
  });
}

class _FakeSavedLinkStore implements SavedLinkStore {
  List<String> links = [];

  @override
  Future<List<String>> readLinks() async => List.of(links);

  @override
  Future<void> writeLinks(List<String> links) async {
    this.links = List.of(links);
  }
}

class _MemoryOnboardingStore implements OnboardingCompletionStore {
  bool value = false;
  @override
  Future<bool> read() async => value;
  @override
  Future<void> write(bool isComplete) async => value = isComplete;
}

class _MemoryCollectionStore implements CollectionStore {
  @override
  Future<List<CollectionRecord>> read() async => [];
  @override
  Future<void> write(List<CollectionRecord> collections) async {}
}
