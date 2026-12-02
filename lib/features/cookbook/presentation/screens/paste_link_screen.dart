import '../../../../core/widgets/crave_snack_bar.dart';
import '../../../../core/theme/crave_colors.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/recipe_page_importer.dart';
import '../../application/open_recipe_editor.dart';
import '../../application/recipe_draft_controller.dart';
import '../../application/saved_links_controller.dart';
import '../../domain/recipe.dart';
import 'recipe_import_progress_screen.dart';
import 'recipe_not_found_screen.dart';
import 'link_import_failed_screen.dart';
import '../../../../app/router/route_names.dart';
import '../widgets/screen_back_leading.dart';

/// Converts recipe structured data when present, with a save-link fallback.
class PasteLinkScreen extends ConsumerStatefulWidget {
  const PasteLinkScreen({super.key});

  @override
  ConsumerState<PasteLinkScreen> createState() => _PasteLinkScreenState();
}

class _PasteLinkScreenState extends ConsumerState<PasteLinkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  bool _isWorking = false;
  Recipe? _previewRecipe;

  @override
  void initState() {
    super.initState();
    _urlController.text = ref.read(recipeDraftProvider).sourceUrl ?? '';
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Uri? _parseWebUrl(String? value) {
    final input = value?.trim() ?? '';
    final uri = Uri.tryParse(input);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return null;
    }
    return uri;
  }

  String? _validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a recipe link.';
    }
    if (_parseWebUrl(value) == null) {
      return 'Enter a valid http or https link.';
    }
    return null;
  }

  Future<void> _saveLink() async {
    if (!_formKey.currentState!.validate()) return;
    final link = _parseWebUrl(_urlController.text)!;
    setState(() => _isWorking = true);
    try {
      final result = await ref
          .read(savedLinksProvider.notifier)
          .save(link.toString());
      if (!mounted) return;
      if (result == SaveLinkResult.alreadySaved) {
        ScaffoldMessenger.of(context).showSnackBar(
          craveSnackBar(
            content: Text('This link is already in your saved links.'),
          ),
        );
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(craveSnackBar(content: Text('Saved on this device.')));
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        craveSnackBar(content: Text("Couldn't save this link. Try again.")),
      );
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _convertToRecipe() async {
    if (!_formKey.currentState!.validate()) return;
    if (_previewRecipe != null) {
      ref.read(recipeDraftProvider.notifier).startFromRecipe(_previewRecipe!);
      openRecipeEditor(context);
      return;
    }
    final link = _parseWebUrl(_urlController.text)!;
    setState(() => _isWorking = true);
    final importer = ref.read(recipePageImporterProvider);
    final abort = Completer<void>();
    final stage = ValueNotifier(RecipeImportStage.fetching);
    final task = importer
        .importRecipe(
          link,
          abortTrigger: abort.future,
          onStage: (value) => stage.value = value,
        )
        .then<RecipeImportProgressResult>(
          (recipe) => RecipeImportProgressResult(recipe: recipe),
          onError: (Object error) => RecipeImportProgressResult(
            failure: error is RecipeImportFailure
                ? error
                : const RecipeImportFailure(
                    'This page could not be read. You can still save the link.',
                    retryable: true,
                  ),
          ),
        );
    final cancelled = await Navigator.of(context).pushNamed<bool>(
      AppRouteNames.importProgress,
      arguments: RecipeImportProgressArgs(
        task: task,
        stage: stage,
        onCancel: () {
          if (!abort.isCompleted) abort.complete();
        },
        uri: link,
      ),
    );
    if (!mounted) return;
    if (cancelled == true) {
      stage.dispose();
      setState(() => _isWorking = false);
      return;
    }
    final result = await task;
    stage.dispose();
    if (!mounted) return;
    setState(() => _isWorking = false);
    if (result.recipe != null) {
      ref.read(recipeDraftProvider.notifier).startFromRecipe(result.recipe!);
      openRecipeEditor(context);
      return;
    }
    if (result.failure?.retryable == true) {
      final action = await Navigator.of(context)
          .pushNamed<LinkImportFailedAction>(
            AppRouteNames.importFailed,
            arguments: link,
          );
      if (!mounted) return;
      if (action == LinkImportFailedAction.saved) {
        Navigator.of(context).pop(true);
      } else if (action == LinkImportFailedAction.retry) {
        await _convertToRecipe();
      }
      return;
    }
    final saved = await Navigator.of(context).pushNamed<bool>(
      AppRouteNames.importNotFound,
      arguments: RecipeNotFoundArgs(
        uri: link,
        message: result.failure?.message,
      ),
    );
    if (saved == true && mounted) Navigator.of(context).pop(true);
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
        appBar: AppBar(
          leadingWidth: ScreenBackLeading.width,
          leading: const ScreenBackLeading(),
          title: Text(
            'Paste a link',
            style: AppTypography.bodyEmphasized.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.screenHorizontalPadding,
            AppSpacing.element,
            AppDimensions.screenHorizontalPadding,
            AppSpacing.large,
          ),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _urlController,
                  onChanged: (_) => setState(() => _previewRecipe = null),
                  validator: _validateUrl,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: AppTypography.body.copyWith(
                    color: context.colors.textPrimary,
                  ),
                  onFieldSubmitted: (_) => _convertToRecipe(),
                  decoration: InputDecoration(
                    hintText: 'Paste a recipe link',
                    prefixIcon: const Icon(Icons.link),
                    filled: true,
                    fillColor: context.colors.divider,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.mediumShape,
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.mediumShape,
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.mediumShape,
                      borderSide: BorderSide(color: context.colors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.section),
                Text(
                  'Crave fetches the page text online, then saves the recipe on your device.',
                  style: AppTypography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                if (_previewRecipe != null) ...[
                  const SizedBox(height: AppSpacing.section),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.divider,
                      borderRadius: AppRadius.mediumShape,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.medium),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_previewRecipe!.sourceImageUrl
                              case final image?) ...[
                            ClipRRect(
                              borderRadius: AppRadius.smallShape,
                              child: Image.network(
                                image,
                                width: 80,
                                height: 80,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.element),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _previewRecipe!.title,
                                  style: AppTypography.headlineSmall.copyWith(
                                    color: context.colors.textPrimary,
                                  ),
                                ),
                                if (_previewRecipe!.sourcePublisher != null ||
                                    _previewRecipe!.durationMinutes !=
                                        null) ...[
                                  const SizedBox(height: AppSpacing.xSmall),
                                  Text(
                                    [
                                      if (_previewRecipe!.sourcePublisher !=
                                          null)
                                        _previewRecipe!.sourcePublisher!,
                                      if (_previewRecipe!.durationMinutes !=
                                          null)
                                        '${_previewRecipe!.durationMinutes!} min',
                                    ].join(' · '),
                                    style: AppTypography.label.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                ],
                                if (_previewRecipe!.ingredients.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.compact),
                                  Text(
                                    '${_previewRecipe!.ingredients.length} ingredients found',
                                    style: AppTypography.label.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                ],
                                if (_previewRecipe!.method.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xSmall),
                                  Text(
                                    '${_previewRecipe!.method.length} steps found',
                                    style: AppTypography.label.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_isWorking) ...[
                  const SizedBox(height: AppSpacing.element),
                  const LinearProgressIndicator(),
                  const SizedBox(height: AppSpacing.compact),
                  Text(
                    'Finding the recipe…',
                    style: AppTypography.label.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.screenHorizontalPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: AppDimensions.buttonHeight,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isWorking ? null : _convertToRecipe,
                    child: Text(
                      _isWorking ? 'Finding recipe…' : 'Convert to recipe',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.compact),
                SizedBox(
                  height: AppDimensions.buttonHeight,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isWorking ? null : _saveLink,
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.divider,
                      foregroundColor: context.colors.textPrimary,
                      disabledBackgroundColor: context.colors.divider,
                      disabledForegroundColor: context.colors.textSecondary,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonShape,
                      ),
                    ),
                    child: Text(_isWorking ? 'Please wait…' : 'Save link only'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
