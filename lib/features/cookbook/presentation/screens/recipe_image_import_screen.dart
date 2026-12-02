import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/permission_recovery.dart';
import '../../application/recipe_draft_controller.dart';

enum RecipeImageImportMode { scan, screenshot }

class RecipeImageImportScreen extends ConsumerStatefulWidget {
  const RecipeImageImportScreen({required this.mode, super.key});

  final RecipeImageImportMode mode;

  @override
  ConsumerState<RecipeImageImportScreen> createState() =>
      _RecipeImageImportScreenState();
}

class _RecipeImageImportScreenState
    extends ConsumerState<RecipeImageImportScreen> {
  final _picker = ImagePicker();
  XFile? _photo;
  bool _reading = false;
  String? _error;

  bool get _isScan => widget.mode == RecipeImageImportMode.scan;
  ImageSource get _source => _isScan ? ImageSource.camera : ImageSource.gallery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pick());
  }

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      final photo = await _picker.pickImage(
        source: _source,
        imageQuality: 95,
        // Shrinks big camera photos natively (also straightens them).
        maxWidth: 2400,
        maxHeight: 2400,
        requestFullMetadata: false,
      );
      if (!mounted) return;
      if (photo == null) {
        setState(() => _error = 'No photo selected. Choose one or go back.');
        return;
      }
      if (_isScan) {
        final croppedPath = await Navigator.of(
          context,
        ).pushNamed<String>('/recipe/scan-crop', arguments: photo.path);
        if (!mounted) return;
        if (croppedPath == null) {
          await _pick();
          return;
        }
        setState(() => _photo = XFile(croppedPath));
      } else {
        setState(() => _photo = photo);
      }
    } on PlatformException catch (error) {
      final code = error.code.toLowerCase();
      final denied = code.contains('denied') || code.contains('restricted');
      if (denied && _isScan) {
        final action = await Navigator.of(
          context,
        ).pushNamed<PermissionRecoveryAction>('/recipe/camera-access-off');
        if (!mounted) return;
        if (action == PermissionRecoveryAction.recipeSaved) {
          Navigator.of(context).pop(true);
        } else if (action == PermissionRecoveryAction.retry) {
          await _pick();
        }
        return;
      }
      if (denied && !_isScan) {
        final action = await Navigator.of(
          context,
        ).pushNamed<PermissionRecoveryAction>('/recipe/photos-access-off');
        if (!mounted) return;
        if (action == PermissionRecoveryAction.recipeSaved) {
          Navigator.of(context).pop(true);
        } else if (action == PermissionRecoveryAction.retry) {
          await _pick();
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        _photo = null;
        _error = _isScan
            ? 'Camera is unavailable. Choose a screenshot or write it yourself.'
            : 'Photos are unavailable. Take a photo or write it yourself.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _photo = null;
        _error = _isScan
            ? 'Camera is unavailable. Choose a screenshot or write it yourself.'
            : 'Photos are unavailable. Take a photo or write it yourself.';
      });
    }
  }

  Future<void> _readRecipe() async {
    final photo = _photo;
    if (photo == null || _reading) return;
    setState(() {
      _reading = true;
      _error = null;
    });
    try {
      final saved = await Navigator.of(
        context,
      ).pushNamed<bool>('/recipe/reading', arguments: photo.path);
      if (saved == true && mounted) Navigator.of(context).pop(true);
    } catch (error, stack) {
      debugPrint('Crave: opening the reading screen failed: $error\n$stack');
      if (mounted) {
        setState(() {
          _reading = false;
          _error =
              'Could not read this image. Try another photo or write it yourself.';
        });
      }
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF1A1411),
    appBar: AppBar(
      backgroundColor: const Color(0xFF1A1411),
      foregroundColor: const Color(0xFFF9F2E5),
      leading: IconButton(
        tooltip: 'Close',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.close),
      ),
      title: Text(
        _isScan ? 'Scan recipe' : 'Choose a screenshot',
        style: AppTypography.bodyEmphasized.copyWith(
          color: const Color(0xFFF9F2E5),
        ),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.element),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 0.78,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E9D5),
                      border: Border.all(
                        color: const Color(0xFFE8B84A),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _photo == null
                          ? Center(
                              child: Text(
                                _isScan
                                    ? 'Take a clear photo of the recipe'
                                    : 'Choose a recipe screenshot',
                                textAlign: TextAlign.center,
                                style: AppTypography.body.copyWith(
                                  color: const Color(0xFF4A342B),
                                ),
                              ),
                            )
                          : Image.file(
                              File(_photo!.path),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: const Color(0xFFF9F2E5),
                ),
              ),
            ),
          if (_error != null)
            TextButton(
              onPressed: () {
                ref.read(recipeDraftProvider.notifier).startBlank();
                Navigator.of(context).pushNamed('/cookbook/paste-text');
              },
              child: const Text('Paste text instead'),
            ),
          if (_error != null && _isScan)
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).pushReplacementNamed('/recipe/screenshot'),
              child: const Text('Choose a screenshot instead'),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reading ? null : _pick,
                    child: Text(_photo == null ? 'Choose photo' : 'Retake'),
                  ),
                ),
                const SizedBox(width: AppSpacing.element),
                Expanded(
                  child: FilledButton(
                    onPressed: _photo == null || _reading ? null : _readRecipe,
                    child: Text(_reading ? 'Reading…' : 'Use this photo'),
                  ),
                ),
              ],
            ),
          ),
          if (_reading) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    ),
  );
}
