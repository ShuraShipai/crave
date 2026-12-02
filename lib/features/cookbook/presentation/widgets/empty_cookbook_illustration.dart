import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The illustrated bowl shown above the empty-Cookbook copy.
class EmptyCookbookIllustration extends StatelessWidget {
  const EmptyCookbookIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox.square(
        dimension: 160,
        child: CustomPaint(painter: _EmptyCookbookPainter()),
      ),
    );
  }
}

class _EmptyCookbookPainter extends CustomPainter {
  const _EmptyCookbookPainter();

  static const _wood = Color(0xFFD5C5AC);
  static const _terracotta = Color(0xFFB04A2E);
  static const _bowlDark = Color(0xFF7A3E22);
  static const _bowlLight = Color(0xFF9A5530);
  static const _noodle = Color(0xFFC0793F);
  static const _pumpkin = Color(0xFFE58A2B);
  static const _cream = Color(0xFFF0D58A);
  static const _herb = Color(0xFF7E9A66);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 200;
    canvas.save();
    canvas.scale(scale);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 200, 200),
      Paint()..color = _wood,
    );
    _paintWoodGrain(canvas);

    canvas.drawCircle(
      const Offset(104, 107),
      84,
      Paint()
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(const Offset(100, 100), 84, Paint()..color = _terracotta);
    canvas.drawCircle(
      const Offset(100, 100),
      67.2,
      Paint()
        ..color = const Color(0x18000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(const Offset(100, 100), 62, Paint()..color = _bowlDark);
    canvas.drawCircle(const Offset(100, 100), 55, Paint()..color = _bowlLight);

    final noodlePaint = Paint()
      ..color = _noodle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final noodles = Path()
      ..moveTo(62, 90)
      ..cubicTo(80, 74, 100, 106, 120, 90)
      ..cubicTo(134, 80, 144, 98, 138, 98)
      ..moveTo(66, 116)
      ..cubicTo(82, 104, 100, 128, 134, 112);
    canvas.drawPath(noodles, noodlePaint);

    _drawRotatedTile(canvas, const Offset(79, 81), _pumpkin, 18, 18, 20);
    _drawRotatedTile(canvas, const Offset(121, 117), _pumpkin, 18, 18, -15);
    _drawRotatedTile(canvas, const Offset(118, 77), _cream, 20, 18, 12);
    _drawRotatedTile(canvas, const Offset(84, 119), _cream, 20, 18, -18);
    _drawHerb(canvas, const Offset(98, 98), 10, 5, -30);
    _drawHerb(canvas, const Offset(128, 92), 9, 4.5, 35);

    canvas.restore();
  }

  void _paintWoodGrain(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0x18000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final y in const <double>[30, 80, 140, 185]) {
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(45, y + 8, 110, y + 7, 200, y - 4);
      canvas.drawPath(path, paint);
    }
  }

  void _drawRotatedTile(
    Canvas canvas,
    Offset center,
    Color color,
    double width,
    double height,
    double degrees,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(degrees * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        const Radius.circular(5),
      ),
      Paint()..color = color,
    );
    canvas.restore();
  }

  void _drawHerb(
    Canvas canvas,
    Offset center,
    double width,
    double height,
    double degrees,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(degrees * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: width * 2,
        height: height * 2,
      ),
      Paint()..color = _herb,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmptyCookbookPainter oldDelegate) => false;
}
