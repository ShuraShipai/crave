import '../theme/crave_colors.dart';
import 'package:flutter/material.dart';

/// The one cross button used to cancel or close a sheet without an answer.
class CraveCloseButton extends StatelessWidget {
  const CraveCloseButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Cancel',
    onPressed: () => Navigator.pop(context),
    icon: Icon(Icons.close, color: context.colors.textSecondary),
  );
}
