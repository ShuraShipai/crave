import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'dismiss_keyboard_on_tap.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';

class CraveApp extends StatelessWidget {
  const CraveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crave',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Dark mode is not built for every screen yet; stay light like the designs.
      themeMode: ThemeMode.light,
      navigatorKey: AppRouter.navigatorKey,
      initialRoute: AppRouteNames.root,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: DismissKeyboardOnTap(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
