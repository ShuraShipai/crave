import '../theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../theme/app_radius.dart';

/// The cream floating card every bottom sheet sits in (designs 43, 48):
/// inset from the screen edges, rounded all round, with a small handle.
class CraveSheetFrame extends StatelessWidget {
  const CraveSheetFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.colors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    ),
  );
}
