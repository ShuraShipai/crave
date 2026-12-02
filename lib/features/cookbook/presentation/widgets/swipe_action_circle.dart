import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The round coloured button that shows behind a recipe row while you swipe.
class SwipeActionCircle extends StatelessWidget {
  const SwipeActionCircle({required this.icon, required this.color, super.key});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Icon(icon, color: AppColors.white, size: 22),
  );
}
