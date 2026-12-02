import '../../../../core/widgets/crave_snack_bar.dart';
import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/saved_links_controller.dart';
import '../widgets/screen_back_leading.dart';

enum LinkImportFailedAction { retry, saved }

class LinkImportFailedScreen extends ConsumerStatefulWidget {
  const LinkImportFailedScreen({required this.uri, super.key});

  final Uri uri;

  @override
  ConsumerState<LinkImportFailedScreen> createState() =>
      _LinkImportFailedScreenState();
}

class _LinkImportFailedScreenState
    extends ConsumerState<LinkImportFailedScreen> {
  bool _saving = false;

  Future<void> _saveLink() async {
    setState(() => _saving = true);
    try {
      await ref.read(savedLinksProvider.notifier).save(widget.uri.toString());
      if (mounted) {
        Navigator.of(context).pop(LinkImportFailedAction.saved);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          craveSnackBar(content: Text("Couldn't save this link. Try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.background,
    appBar: AppBar(
      leadingWidth: ScreenBackLeading.width,
      leading: const ScreenBackLeading(),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.screenHorizontalPadding,
        ),
        child: Column(
          children: [
            const Spacer(),
            Icon(Icons.link_off, size: 48, color: context.colors.primary),
            const SizedBox(height: AppSpacing.section),
            Text(
              "Couldn't read this link",
              textAlign: TextAlign.center,
              style: AppTypography.headlineLarge.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.compact),
            Text(
              'The page didn’t load or has no recipe. Check your connection and try again.',
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: FilledButton(
                onPressed: _saving
                    ? null
                    : () => Navigator.of(
                        context,
                      ).pop(LinkImportFailedAction.retry),
                child: const Text('Try again'),
              ),
            ),
            const SizedBox(height: AppSpacing.compact),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: FilledButton.tonal(
                onPressed: _saving ? null : _saveLink,
                child: Text(_saving ? 'Saving…' : 'Save link only'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
