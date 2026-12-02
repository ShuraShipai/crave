import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/screen_back_leading.dart';

Uint8List _encodeJpeg(img.Image image) => img.encodeJpg(image, quality: 92);

class RecipeScanCropScreen extends StatefulWidget {
  const RecipeScanCropScreen({required this.imagePath, super.key});

  final String imagePath;

  @override
  State<RecipeScanCropScreen> createState() => _RecipeScanCropScreenState();
}

class _RecipeScanCropScreenState extends State<RecipeScanCropScreen> {
  Rect _crop = const Rect.fromLTRB(.08, .08, .92, .92);
  img.Image? _decodedImage;
  bool _imageFailed = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      // Decoding a full camera photo is slow; do it off the main thread so
      // the screen does not freeze.
      final decoded = await compute(
        img.decodeImage,
        await File(widget.imagePath).readAsBytes(),
      );
      if (mounted) {
        setState(() {
          _decodedImage = decoded;
          _imageFailed = decoded == null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _imageFailed = true);
    }
  }

  void _moveCorner(int corner, Offset delta, Size size) {
    final current = _corner(corner);
    final x = (current.dx + delta.dx / size.width).clamp(0.0, 1.0);
    final y = (current.dy + delta.dy / size.height).clamp(0.0, 1.0);
    const gap = .12;
    setState(() {
      _crop = switch (corner) {
        0 => Rect.fromLTRB(
          x.clamp(0, _crop.right - gap),
          y.clamp(0, _crop.bottom - gap),
          _crop.right,
          _crop.bottom,
        ),
        1 => Rect.fromLTRB(
          _crop.left,
          y.clamp(0, _crop.bottom - gap),
          x.clamp(_crop.left + gap, 1),
          _crop.bottom,
        ),
        2 => Rect.fromLTRB(
          _crop.left,
          _crop.top,
          x.clamp(_crop.left + gap, 1),
          y.clamp(_crop.top + gap, 1),
        ),
        _ => Rect.fromLTRB(
          x.clamp(0, _crop.right - gap),
          _crop.top,
          _crop.right,
          y.clamp(_crop.top + gap, 1),
        ),
      };
    });
  }

  Future<void> _useScan() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final original = _decodedImage;
      if (original == null) throw const FormatException('Unsupported image');
      final left = (_crop.left * original.width).round().clamp(
        0,
        original.width - 1,
      );
      final top = (_crop.top * original.height).round().clamp(
        0,
        original.height - 1,
      );
      final right = (_crop.right * original.width).round().clamp(
        left + 1,
        original.width,
      );
      final bottom = (_crop.bottom * original.height).round().clamp(
        top + 1,
        original.height,
      );
      final cropped = img.copyCrop(
        original,
        x: left,
        y: top,
        width: right - left,
        height: bottom - top,
      );
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/crave-scan-${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(await compute(_encodeJpeg, cropped));
      if (mounted) Navigator.of(context).pop(file.path);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not crop this image. Try another photo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF1A1411),
    appBar: AppBar(
      backgroundColor: const Color(0xFF1A1411),
      foregroundColor: const Color(0xFFF9F2E5),
      leadingWidth: ScreenBackLeading.width,
      leading: const ScreenBackLeading(),
      title: Text(
        'Check scan',
        style: AppTypography.bodyEmphasized.copyWith(
          color: const Color(0xFFF9F2E5),
        ),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.element),
          Text(
            'Drag the corners to crop.',
            style: AppTypography.body.copyWith(color: const Color(0xFFF9F2E5)),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final decoded = _decodedImage;
                if (decoded == null) {
                  return Center(
                    child: _imageFailed
                        ? const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white,
                          )
                        : const CircularProgressIndicator(
                            color: Color(0xFFE8B84A),
                          ),
                  );
                }
                final ratio = decoded.width / decoded.height;
                final width = constraints.maxWidth;
                final height = (width / ratio).clamp(
                  1.0,
                  constraints.maxHeight,
                );
                final displayWidth = height * ratio;
                return Center(
                  child: SizedBox(
                    width: displayWidth,
                    height: height,
                    child: LayoutBuilder(
                      builder: (context, box) => Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(File(widget.imagePath), fit: BoxFit.fill),
                          CustomPaint(painter: _CropShadePainter(_crop)),
                          Positioned.fromRect(
                            rect: Rect.fromLTRB(
                              _crop.left * box.maxWidth,
                              _crop.top * box.maxHeight,
                              _crop.right * box.maxWidth,
                              _crop.bottom * box.maxHeight,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFE8B84A),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          for (var i = 0; i < 4; i++)
                            Positioned(
                              left: _corner(i).dx * box.maxWidth - 16,
                              top: _corner(i).dy * box.maxHeight - 16,
                              child: GestureDetector(
                                onPanUpdate: (details) {
                                  _moveCorner(
                                    i,
                                    details.delta,
                                    Size(box.maxWidth, box.maxHeight),
                                  );
                                },
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8B84A),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.compact),
              child: Text(
                _error!,
                style: AppTypography.body.copyWith(
                  color: const Color(0xFFF9F2E5),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(
              AppDimensions.screenHorizontalPadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Retake'),
                  ),
                ),
                const SizedBox(width: AppSpacing.element),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _useScan,
                    child: Text(_saving ? 'Preparing…' : 'Use scan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Offset _corner(int index) => switch (index) {
    0 => Offset(_crop.left, _crop.top),
    1 => Offset(_crop.right, _crop.top),
    2 => Offset(_crop.right, _crop.bottom),
    _ => Offset(_crop.left, _crop.bottom),
  };
}

class _CropShadePainter extends CustomPainter {
  const _CropShadePainter(this.crop);
  final Rect crop;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      crop.left * size.width,
      crop.top * size.height,
      crop.right * size.width,
      crop.bottom * size.height,
    );
    final paint = Paint()..color = Colors.black.withValues(alpha: .48);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRect(rect),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropShadePainter oldDelegate) =>
      crop != oldDelegate.crop;
}
