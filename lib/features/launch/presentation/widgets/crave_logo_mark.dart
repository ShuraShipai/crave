import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The Crave burger mark from the launch-screen SVG reference.
class CraveLogoMark extends StatelessWidget {
  const CraveLogoMark({super.key});

  static const double size = 120;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Crave logo',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: const CustomPaint(painter: _CraveLogoPainter()),
        ),
      ),
    );
  }
}

class _CraveLogoPainter extends CustomPainter {
  const _CraveLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 96, size.height / 96);

    final clayPaint = Paint()..color = AppColors.primary;
    final creamPaint = Paint()..color = AppColors.background;
    final turmericPaint = Paint()..color = AppColors.accent;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 50, 12, 9),
        const Radius.circular(4.5),
      ),
      clayPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(79, 50, 12, 9),
        const Radius.circular(4.5),
      ),
      clayPaint,
    );

    final lowerBun = Path()
      ..moveTo(16, 45)
      ..lineTo(80, 45)
      ..lineTo(80, 68)
      ..cubicTo(80, 75.732, 73.732, 82, 66, 82)
      ..lineTo(30, 82)
      ..cubicTo(22.268, 82, 16, 75.732, 16, 68)
      ..close();
    canvas.drawPath(lowerBun, clayPaint);

    final upperBun = Path()
      ..moveTo(17, 43)
      ..cubicTo(17, 28, 29, 24, 48, 24)
      ..cubicTo(67, 24, 79, 28, 79, 43)
      ..close();
    canvas.drawPath(upperBun, clayPaint);

    final bunSeamPaint = Paint()
      ..color = AppColors.background
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(14, 44), const Offset(82, 44), bunSeamPaint);

    canvas.drawCircle(const Offset(48, 17), 6, turmericPaint);
    for (final center in const [
      Offset(34, 63),
      Offset(48, 63),
      Offset(62, 63),
    ]) {
      canvas.drawCircle(center, 3.6, creamPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CraveLogoPainter oldDelegate) => false;
}
