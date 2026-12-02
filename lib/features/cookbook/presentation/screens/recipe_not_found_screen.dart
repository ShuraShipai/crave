import '../../../../core/widgets/crave_snack_bar.dart';
import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/saved_links_controller.dart';
import '../../application/recipe_draft_controller.dart';
import '../widgets/pill_button.dart';
import '../widgets/screen_back_leading.dart';

class RecipeNotFoundArgs {
  const RecipeNotFoundArgs({required this.uri, this.message});
  final Uri uri;
  final String? message;
}

class RecipeNotFoundScreen extends ConsumerStatefulWidget {
  const RecipeNotFoundScreen({required this.uri, this.message, super.key});

  final Uri uri;
  final String? message;

  @override
  ConsumerState<RecipeNotFoundScreen> createState() =>
      _RecipeNotFoundScreenState();
}

class _RecipeNotFoundScreenState extends ConsumerState<RecipeNotFoundScreen> {
  bool _saving = false;

  Future<void> _saveLink() async {
    setState(() => _saving = true);
    try {
      final result = await ref
          .read(savedLinksProvider.notifier)
          .save(widget.uri.toString());
      if (!mounted) return;
      if (result == SaveLinkResult.alreadySaved) {
        ScaffoldMessenger.of(context).showSnackBar(
          craveSnackBar(content: Text('This link is already saved.')),
        );
      }
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          craveSnackBar(content: Text('Could not save this link. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _pasteDescription() {
    ref.read(recipeDraftProvider.notifier).startFromUrl(widget.uri.toString());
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
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.screenHorizontalPadding,
        ),
        child: Column(
          children: [
            const Spacer(),
            CircleAvatar(
              radius: 40,
              backgroundColor: context.colors.peach,
              child: Icon(
                Icons.restaurant_menu_outlined,
                color: context.colors.textPrimary,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            Text(
              widget.uri.host.contains('youtube') ||
                      widget.uri.host.contains('youtu.be')
                  ? 'No recipe found in this video'
                  : 'No recipe found on this page',
              textAlign: TextAlign.center,
              style: AppTypography.headlineLarge.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.compact),
            Text(
              widget.message ??
                  'The page does not include recipe ingredients and steps. You can still keep the link.',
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
                onPressed: _saving ? null : _saveLink,
                child: Text(_saving ? 'Saving…' : 'Save as a link'),
              ),
            ),
            const SizedBox(height: AppSpacing.compact),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: PillButton(
                label: 'Paste the description instead',
                secondary: true,
                onPressed: _saving ? null : _pasteDescription,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
