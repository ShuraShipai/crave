import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import 'wizard_back_button.dart';

/// The one back control for every screen's top bar: the round arrow from the
/// New recipe header. Use it as AppBar.leading together with
/// leadingWidth: ScreenBackLeading.width.
class ScreenBackLeading extends StatelessWidget {
  const ScreenBackLeading({this.onPressed, super.key});

  static const double width = 68;

  /// Defaults to going back one screen.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 16),
    child: Align(
      alignment: Alignment.centerLeft,
      child: WizardBackButton(
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
        color: context.colors.textPrimary,
      ),
    ),
  );
}
