import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_settings_store.dart';
import '../domain/app_settings.dart';

final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (ref) => SharedPreferencesAppSettingsStore(),
);

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

/// Holds the settings. Starts with the defaults (light) and swaps in the saved
/// ones as soon as they are read from the phone.
class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _load();
    return const AppSettings();
  }

  Future<void> _load() async {
    try {
      state = await ref.read(appSettingsStoreProvider).read();
    } catch (_) {
      // Unreadable settings: keep the defaults (light) rather than fail.
    }
  }

  Future<void> _set(AppSettings next) async {
    state = next;
    try {
      await ref.read(appSettingsStoreProvider).write(next);
    } catch (_) {
      // The change still applies for this session.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _set(state.copyWith(themeMode: mode));

  Future<void> setUnits(MeasurementUnits units) =>
      _set(state.copyWith(units: units));

  Future<void> setDefaultPortions(int portions) =>
      _set(state.copyWith(defaultPortions: portions.clamp(1, 99)));

  Future<void> setKeepScreenOn(bool value) =>
      _set(state.copyWith(keepScreenOn: value));

  Future<void> setTimerNotifications(bool value) =>
      _set(state.copyWith(timerNotifications: value));
}
