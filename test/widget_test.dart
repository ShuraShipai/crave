import 'package:crave/app/crave_app.dart';
import 'package:crave/features/launch/presentation/screens/launch_screen.dart';
import 'package:crave/features/launch/presentation/widgets/crave_logo_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Crave app starts with its configured theme', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CraveApp()));

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'Crave');
    expect(materialApp.theme, isNotNull);
    expect(materialApp.darkTheme, isNotNull);
    expect(find.byType(LaunchScreen), findsOneWidget);
    expect(find.byType(CraveLogoMark), findsOneWidget);
  });
}
