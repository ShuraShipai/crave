import '../../../../core/theme/crave_colors.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../../app/onboarding_complete_provider.dart';
import '../../../../app/router/route_names.dart';
import '../widgets/crave_logo_mark.dart';

/// Branded, content-free opening screen shown by the current root route.
class LaunchScreen extends ConsumerStatefulWidget {
  const LaunchScreen({super.key});

  @override
  ConsumerState<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends ConsumerState<LaunchScreen> {
  static const _welcomeDelay = Duration(seconds: 1);
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(_welcomeDelay, _openInitialDestination);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  Future<void> _openInitialDestination() async {
    final hasCompletedOnboarding = await ref
        .read(onboardingCompleteProvider.notifier)
        .load();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      hasCompletedOnboarding ? AppRouteNames.home : AppRouteNames.welcome,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: context.colors.background,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: context.colors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: const Center(child: CraveLogoMark()),
      ),
    );
  }
}
