import '../theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import 'crave_close_button.dart';

/// A bottom sheet's serif title with a close (cross) button on the right.
/// The cross closes the sheet without an answer, so sheets need no Cancel
/// button.
class SheetTitleRow extends StatelessWidget {
  const SheetTitleRow({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            title,
            style: AppTypography.headlineLarge.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
      ),
      const CraveCloseButton(),
    ],
  );
}
