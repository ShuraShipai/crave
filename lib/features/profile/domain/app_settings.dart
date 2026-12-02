import 'package:flutter/material.dart';

enum MeasurementUnits { metric, usCups }

/// What the Preferences screen lets her change. Light is the default.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.light,
    this.units = MeasurementUnits.metric,
    this.defaultPortions = 2,
    this.keepScreenOn = true,
    this.timerNotifications = true,
  });

  final ThemeMode themeMode;
  final MeasurementUnits units;
  final int defaultPortions;
  final bool keepScreenOn;
  final bool timerNotifications;

  AppSettings copyWith({
    ThemeMode? themeMode,
    MeasurementUnits? units,
    int? defaultPortions,
    bool? keepScreenOn,
    bool? timerNotifications,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    units: units ?? this.units,
    defaultPortions: defaultPortions ?? this.defaultPortions,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    timerNotifications: timerNotifications ?? this.timerNotifications,
  );
}
