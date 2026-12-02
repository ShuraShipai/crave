import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The one cross button used to cancel or close a sheet without an answer.
class CraveCloseButton extends StatelessWidget {
  const CraveCloseButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Cancel',
    onPressed: () => Navigator.pop(context),
    icon: const Icon(Icons.close, color: AppColors.textSecondary),
  );
}
