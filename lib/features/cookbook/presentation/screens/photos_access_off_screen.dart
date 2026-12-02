import '../../../../core/widgets/crave_snack_bar.dart';
import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/permission_recovery.dart';
import '../../application/recipe_draft_controller.dart';
import '../widgets/screen_back_leading.dart';

class PhotosAccessOffScreen extends ConsumerStatefulWidget {
  const PhotosAccessOffScreen({super.key});

  @override
  ConsumerState<PhotosAccessOffScreen> createState() =>
      _PhotosAccessOffScreenState();
}

class _PhotosAccessOffScreenState extends ConsumerState<PhotosAccessOffScreen>
    with WidgetsBindingObserver {
  bool _openingSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_openingSettings && state == AppLifecycleState.resumed && mounted) {
      _openingSettings = false;
      Navigator.of(context).pop(PermissionRecoveryAction.retry);
    }
  }

  Future<void> _openSettings() async {
    _openingSettings = true;
    try {
      await PermissionRecovery.openAppSettings();
    } catch (_) {
      _openingSettings = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          craveSnackBar(content: Text('Could not open Settings.')),
        );
      }
    }
  }

  void _pasteText() {
    ref.read(recipeDraftProvider.notifier).startBlank();
    Navigator.of(context).pushNamed('/cookbook/paste-text');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.background,
    appBar: AppBar(
      leadingWidth: ScreenBackLeading.width,
      leading: const ScreenBackLeading(),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 90, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: context.colors.peach,
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: context.colors.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Photos access is off',
                    style: AppTypography.headlineLarge.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.compact),
                  Text(
                    'Turn it on in Settings to import a screenshot, or write the recipe yourself.',
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(
                AppDimensions.screenHorizontalPadding,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: AppDimensions.buttonHeight,
                    child: FilledButton(
                      onPressed: _openSettings,
                      child: const Text('Open Settings'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.compact),
                  SizedBox(
                    width: double.infinity,
                    height: AppDimensions.buttonHeight,
                    child: FilledButton.tonal(
                      onPressed: _pasteText,
                      child: const Text('Paste text instead'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
