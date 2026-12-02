import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/profile/application/app_settings_controller.dart';
import 'dismiss_keyboard_on_tap.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';

class CraveApp extends ConsumerWidget {
  const CraveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appSettingsProvider.select((s) => s.themeMode));
    return MaterialApp(
      title: 'Crave',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Light is the default; the Appearance setting in Preferences changes it.
      themeMode: themeMode,
      navigatorKey: AppRouter.navigatorKey,
      initialRoute: AppRouteNames.root,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: DismissKeyboardOnTap(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
