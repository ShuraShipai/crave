import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'pill_button.dart';
import 'recipe_timer_dialog_result.dart';

/// Sheet content for setting, changing or removing a step timer.
class RecipeTimerSheet extends StatefulWidget {
  const RecipeTimerSheet({super.key, this.initialMinutes});

  final int? initialMinutes;

  @override
  State<RecipeTimerSheet> createState() => _RecipeTimerSheetState();
}

class _RecipeTimerSheetState extends State<RecipeTimerSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialMinutes?.toString() ?? '',
  );

  int? _positiveInteger(String value) {
    final result = int.tryParse(value.trim());
    return result != null && result > 0 ? result : null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Add a timer',
        style: AppTypography.headlineLarge.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(hintText: 'Minutes'),
      ),
      const SizedBox(height: 14),
      PillButton(
        label: 'Save timer',
        onPressed: () {
          final minutes = _positiveInteger(_controller.text);
          if (minutes != null) {
            Navigator.pop(context, RecipeTimerDialogResult.set(minutes));
          }
        },
      ),
      if (widget.initialMinutes != null) ...[
        const SizedBox(height: 10),
        PillButton(
          label: 'Remove timer',
          secondary: true,
          onPressed: () =>
              Navigator.pop(context, const RecipeTimerDialogResult.remove()),
        ),
      ],
      const SizedBox(height: 10),
      PillButton(
        label: 'Cancel',
        secondary: true,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}
