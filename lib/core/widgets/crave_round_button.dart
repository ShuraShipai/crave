import '../theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// The floating round icon button used in screen headers (the + on Cookbook,
/// Collections, and the more and + buttons inside a collection).
class CraveRoundButton extends StatelessWidget {
  const CraveRoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.elevatedSurface.withValues(alpha: 0.78),
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: context.colors.textPrimary.withValues(alpha: 0.16),
          offset: const Offset(0, 2),
          blurRadius: 8,
        ),
      ],
      border: Border.all(
        color: AppColors.white.withValues(alpha: 0.47),
        width: 0.5,
      ),
    ),
    child: SizedBox(
      width: AppDimensions.iconButtonSize,
      height: AppDimensions.iconButtonSize,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: Icon(
          icon,
          size: AppDimensions.icon,
          color: context.colors.textPrimary,
        ),
      ),
    ),
  );
}
