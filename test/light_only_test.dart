import 'package:crave/app/crave_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app stays light even when the phone is in dark mode', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const CraveApp());
    final context = tester.element(find.byType(Navigator).first);
    expect(Theme.of(context).brightness, Brightness.light);
  });
}
