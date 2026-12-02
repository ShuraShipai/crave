import 'package:crave/app/crave_app.dart';
import 'package:crave/features/profile/application/app_settings_controller.dart';
import 'package:crave/features/profile/data/app_settings_store.dart';
import 'package:crave/features/profile/domain/app_settings.dart';
import 'package:crave/features/profile/presentation/screens/preferences_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore implements AppSettingsStore {
  _MemoryStore([this.saved = const AppSettings()]);
  AppSettings saved;
  @override
  Future<AppSettings> read() async => saved;
  @override
  Future<void> write(AppSettings settings) async => saved = settings;
}

void main() {
  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Navigator).first)).brightness;

  testWidgets('a fresh install is light even when the phone is dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appSettingsStoreProvider.overrideWithValue(_MemoryStore())],
        child: const CraveApp(),
      ),
    );
    await tester.pump();
    expect(brightness(tester), Brightness.light);
  });

  testWidgets('a saved Dark setting makes the app dark', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingsStoreProvider.overrideWithValue(
            _MemoryStore(const AppSettings(themeMode: ThemeMode.dark)),
          ),
        ],
        child: const CraveApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(brightness(tester), Brightness.dark);
  });

  testWidgets('choosing Dark in Preferences switches and saves it', (
    tester,
  ) async {
    final store = _MemoryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appSettingsStoreProvider.overrideWithValue(store)],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            themeMode: ref.watch(appSettingsProvider).themeMode,
            darkTheme: ThemeData.dark(),
            home: const PreferencesScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text(
        'Your recipes are saved only on this phone. '
        'If you delete the app, they will be deleted.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(store.saved.themeMode, ThemeMode.dark);
  });
}
