import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.verticalPadding = 38,
    this.pinActionToBottom = false,
    super.key,
  });
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double verticalPadding;
  final bool pinActionToBottom;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      Text(
        title,
        style: AppTypography.headlineLarge.copyWith(
          color: context.colors.textPrimary,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSpacing.element),
      Text(
        message,
        style: AppTypography.body.copyWith(color: context.colors.textSecondary),
        textAlign: TextAlign.center,
      ),
      if (pinActionToBottom && actionLabel != null) const Spacer(),
      if (actionLabel != null) ...[
        const SizedBox(height: AppSpacing.large),
        FilledButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    ];
    final column = Column(
      mainAxisSize: pinActionToBottom ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    if (pinActionToBottom) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: column,
      );
    }
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: column,
      ),
    );
  }
}
