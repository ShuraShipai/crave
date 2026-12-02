import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/recipe_page_importer.dart';
import '../../domain/recipe.dart';
import '../widgets/screen_back_leading.dart';

class RecipeImportProgressResult {
  const RecipeImportProgressResult({this.recipe, this.failure});

  final Recipe? recipe;
  final RecipeImportFailure? failure;
}

class RecipeImportProgressArgs {
  const RecipeImportProgressArgs({
    required this.task,
    required this.stage,
    required this.onCancel,
    required this.uri,
  });

  final Future<RecipeImportProgressResult> task;
  final ValueListenable<RecipeImportStage> stage;
  final VoidCallback onCancel;
  final Uri uri;
}

class RecipeImportProgressScreen extends StatefulWidget {
  const RecipeImportProgressScreen({
    required this.task,
    required this.stage,
    required this.onCancel,
    required this.uri,
    super.key,
  });

  final Future<RecipeImportProgressResult> task;
  final ValueListenable<RecipeImportStage> stage;
  final VoidCallback onCancel;
  final Uri uri;

  @override
  State<RecipeImportProgressScreen> createState() =>
      _RecipeImportProgressScreenState();
}

class _RecipeImportProgressScreenState
    extends State<RecipeImportProgressScreen> {
  bool _closed = false;

  bool get _isVideo =>
      widget.uri.host.toLowerCase().contains('youtube.com') ||
      widget.uri.host.toLowerCase().contains('youtu.be');

  List<String> get _labels => _isVideo
      ? const [
          'Fetching video info',
          'Reading the description',
          'Finding the recipe',
          'Structuring ingredients and steps',
        ]
      : const [
          'Opening the page',
          'Reading recipe details',
          'Finding the recipe',
          'Structuring ingredients and steps',
        ];

  @override
  void initState() {
    super.initState();
    widget.task.then((_) {
      if (mounted && !_closed) {
        _closed = true;
        Navigator.of(context).pop(false);
      }
    });
  }

  void _close() {
    _closed = true;
    Navigator.of(context).pop(false);
  }

  void _cancel() {
    _closed = true;
    widget.onCancel();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.background,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leadingWidth: ScreenBackLeading.width,
      leading: ScreenBackLeading(onPressed: _close),
      title: const Text('Finding the recipe'),
    ),
    body: SafeArea(
      child: Column(
        children: [
          const Spacer(),
          Icon(Icons.auto_awesome, size: 42, color: context.colors.primary),
          const SizedBox(height: AppSpacing.element),
          Text(
            'Finding the recipe',
            style: AppTypography.headlineLarge.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xSmall),
          Text(
            'You can close this. We’ll keep going.',
            style: AppTypography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          ValueListenableBuilder<RecipeImportStage>(
            valueListenable: widget.stage,
            builder: (context, stage, _) {
              final stageIndex = RecipeImportStage.values.indexOf(stage);
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenHorizontalPadding,
                ),
                child: Column(
                  children: List.generate(_labels.length, (index) {
                    final complete = index < stageIndex;
                    final active = index == stageIndex;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        complete
                            ? Icons.check
                            : active
                            ? Icons.auto_awesome_outlined
                            : Icons.remove,
                        color: complete || active
                            ? context.colors.primary
                            : context.colors.textSecondary,
                      ),
                      title: Text(
                        _labels[index],
                        style: AppTypography.body.copyWith(
                          color: active || complete
                              ? context.colors.textPrimary
                              : context.colors.textSecondary,
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
          const Spacer(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(
                AppDimensions.screenHorizontalPadding,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: FilledButton.tonal(
                  onPressed: _cancel,
                  child: const Text('Cancel import'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
