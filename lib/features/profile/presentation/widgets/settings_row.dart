import 'package:flutter/material.dart';

import '../../../../core/theme/crave_colors.dart';

/// One line in a settings list: label on the left, a value or control on the
/// right, hairline underneath. At least 52 px tall so it is easy to tap.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.label,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}
