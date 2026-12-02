import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The one dustbin button used to remove the thing a sheet or row is about.
class CraveDeleteButton extends StatelessWidget {
  const CraveDeleteButton({
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 54, height: 54),
    icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
  );
}
