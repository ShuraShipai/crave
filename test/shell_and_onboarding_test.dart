import 'package:crave/app/crave_app.dart';
import 'package:crave/app/onboarding_complete_provider.dart';
import 'package:crave/app/router/app_navigation_shell.dart';
import 'package:crave/features/cookbook/presentation/screens/cookbook_home_screen.dart';
import 'package:crave/features/launch/presentation/screens/launch_screen.dart';
import 'package:crave/features/profile/presentation/screens/profile_screen.dart';
import 'package:crave/features/shopping/presentation/screens/shopping_screen.dart';
import 'package:crave/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:crave/features/collections/presentation/screens/collections_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'first launch welcomes, then Get started opens home and saves flag',
    (tester) async {
      final store = _MemoryOnboardingStore();
      final container = ProviderContainer(
        overrides: [
          onboardingCompletionStoreProvider.overrideWithValue(store),
          collectionStoreProvider.overrideWithValue(_MemoryCollectionStore()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const CraveApp(),
        ),
      );
      expect(find.byType(LaunchScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(store.isComplete, isTrue);
      expect(container.read(onboardingCompleteProvider), isTrue);
      expect(find.byType(AppNavigationShell), findsOneWidget);
      expect(find.byType(CookbookHomeScreen), findsOneWidget);
      expect(find.byType(WelcomeScreen), findsNothing);
    },
  );

  testWidgets('a later launch skips Welcome after onboarding is complete', (
    tester,
  ) async {
    final store = _MemoryOnboardingStore()..isComplete = true;
    final container = ProviderContainer(
      overrides: [
        onboardingCompletionStoreProvider.overrideWithValue(store),
        collectionStoreProvider.overrideWithValue(_MemoryCollectionStore()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CraveApp()),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(AppNavigationShell), findsOneWidget);
    expect(find.byType(CookbookHomeScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
  });

  testWidgets(
    'switching tabs retains tab state and selected tab pops to root',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppNavigationShell(
            cookbook: Scaffold(
              body: Column(
                children: [
                  const TextField(key: ValueKey('cookbook-field')),
                  Builder(
                    builder: (context) => TextButton(
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const Scaffold(
                            body: Center(child: Text('Nested destination')),
                          ),
                        ),
                      ),
                      child: const Text('Push nested destination'),
                    ),
                  ),
                ],
              ),
            ),
            collections: const Scaffold(body: Text('Collections')),
            shopping: const ShoppingScreen(),
            profile: const ProfileScreen(),
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('cookbook-field')),
        'kept',
      );
      await tester.tap(find.text('Push nested destination'));
      await tester.pumpAndSettle();
      expect(find.text('Nested destination'), findsOneWidget);

      await tester.tap(find.byTooltip('Shopping'));
      await tester.pumpAndSettle();
      expect(find.byType(ShoppingScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Cookbook'));
      await tester.pumpAndSettle();
      expect(find.text('Nested destination'), findsOneWidget);
      await tester.tap(find.byTooltip('Cookbook'));
      await tester.pumpAndSettle();
      expect(find.text('Nested destination'), findsNothing);
      expect(find.text('kept'), findsOneWidget);
    },
  );

  testWidgets('the shell renders and switches tabs with a dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.dark,
        home: AppNavigationShell(
          cookbook: const Scaffold(body: Text('Cookbook root')),
          collections: const Scaffold(body: Text('Collections root')),
          shopping: const ShoppingScreen(),
          profile: const ProfileScreen(),
        ),
      ),
    );

    expect(find.text('Cookbook root'), findsOneWidget);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}

class _MemoryOnboardingStore implements OnboardingCompletionStore {
  bool isComplete = false;

  @override
  Future<bool> read() async => isComplete;

  @override
  Future<void> write(bool isComplete) async {
    this.isComplete = isComplete;
  }
}

class _MemoryCollectionStore implements CollectionStore {
  @override
  Future<List<CollectionRecord>> read() async => [];
  @override
  Future<void> write(List<CollectionRecord> collections) async {}
}
