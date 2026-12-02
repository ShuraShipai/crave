import '../../../../core/theme/crave_colors.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/recipe_text_parser.dart';
import '../../application/recipe_text_recognizer.dart';
import '../../application/open_recipe_editor.dart';
import '../../application/recipe_draft_controller.dart';
import '../widgets/screen_back_leading.dart';

class RecipeReadingScreen extends ConsumerStatefulWidget {
  const RecipeReadingScreen({required this.imagePath, super.key});

  final String imagePath;

  @override
  ConsumerState<RecipeReadingScreen> createState() =>
      _RecipeReadingScreenState();
}

class _RecipeReadingScreenState extends ConsumerState<RecipeReadingScreen> {
  String? _recognizedText;
  String? _error;
  bool _reading = true;
  bool _openingEditor = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  Future<void> _read() async {
    setState(() {
      _reading = true;
      _error = null;
    });
    try {
      final text = await RecipeTextRecognizer().recognize(widget.imagePath);
      if (!mounted) return;
      if (text.trim().isEmpty) {
        setState(() {
          _recognizedText = null;
          _error =
              'No recipe text found. Retake the photo or write it yourself.';
        });
      } else {
        setState(() => _recognizedText = text.trim());
      }
    } catch (error, stack) {
      debugPrint('Crave: recipe reading failed: $error\n$stack');
      if (mounted) {
        setState(
          () => _error =
              'Could not read this image. Retake it or write it yourself.',
        );
      }
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  Future<void> _continueToEditor() async {
    final text = _recognizedText ?? '';
    if (_openingEditor || _reading) return;
    setState(() => _openingEditor = true);
    ref.read(recipeDraftProvider.notifier).startFromText(text);
    if (mounted) openRecipeEditor(context);
    if (mounted) setState(() => _openingEditor = false);
  }

  Future<void> _writeManually() async {
    ref.read(recipeDraftProvider.notifier).startBlank();
    if (mounted) openRecipeEditor(context);
  }

  @override
  Widget build(BuildContext context) {
    final preview = _recognizedText == null
        ? null
        : parseRecipeText(_recognizedText!);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        leadingWidth: ScreenBackLeading.width,
        leading: const ScreenBackLeading(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.screenHorizontalPadding,
                  AppSpacing.element,
                  AppDimensions.screenHorizontalPadding,
                  AppSpacing.element,
                ),
                children: [
                  if (_recognizedText == null)
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: ColoredBox(
                          color: Colors.white,
                          child: Image.file(
                            File(widget.imagePath),
                            width: 240,
                            height: 300,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const SizedBox(
                              width: 240,
                              height: 300,
                              child: Icon(Icons.description_outlined, size: 48),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 250),
                        padding: const EdgeInsets.all(AppSpacing.medium),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18000000),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              preview?.title.isNotEmpty == true
                                  ? preview!.title
                                  : 'Recipe text',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headlineSmall.copyWith(
                                color: context.colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.compact),
                            Text(
                              _recognizedText!,
                              maxLines: 8,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body.copyWith(
                                color: context.colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.section),
                  Text(
                    _reading ? 'Reading your recipe' : 'Reading your recipe',
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineLarge.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xSmall),
                  Text(
                    'Happens on this phone. No internet needed.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  if (_reading) ...[
                    const SizedBox(height: AppSpacing.element),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.element),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    TextButton(
                      onPressed: _read,
                      child: const Text('Try again'),
                    ),
                    TextButton(
                      onPressed: _writeManually,
                      child: const Text('Write it yourself'),
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(
                  AppDimensions.screenHorizontalPadding,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: FilledButton(
                    onPressed: _openingEditor || _reading
                        ? null
                        : _continueToEditor,
                    child: Text(
                      _openingEditor ? 'Opening…' : 'Continue to recipe',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
