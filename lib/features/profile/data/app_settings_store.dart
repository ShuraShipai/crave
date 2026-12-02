import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

abstract interface class AppSettingsStore {
  Future<AppSettings> read();

  Future<void> write(AppSettings settings);
}

class SharedPreferencesAppSettingsStore implements AppSettingsStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<AppSettings> read() async {
    final mode = await _preferences.getString('crave.theme_mode');
    final units = await _preferences.getString('crave.units');
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (value) => value.name == mode,
        orElse: () => ThemeMode.light,
      ),
      units: MeasurementUnits.values.firstWhere(
        (value) => value.name == units,
        orElse: () => MeasurementUnits.metric,
      ),
      defaultPortions: await _preferences.getInt('crave.default_portions') ?? 2,
      keepScreenOn: await _preferences.getBool('crave.keep_screen_on') ?? true,
      timerNotifications:
          await _preferences.getBool('crave.timer_notifications') ?? true,
    );
  }

  @override
  Future<void> write(AppSettings settings) async {
    await _preferences.setString('crave.theme_mode', settings.themeMode.name);
    await _preferences.setString('crave.units', settings.units.name);
    await _preferences.setInt(
      'crave.default_portions',
      settings.defaultPortions,
    );
    await _preferences.setBool('crave.keep_screen_on', settings.keepScreenOn);
    await _preferences.setBool(
      'crave.timer_notifications',
      settings.timerNotifications,
    );
  }
}
