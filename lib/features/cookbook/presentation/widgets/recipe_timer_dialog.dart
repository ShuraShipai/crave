import 'package:flutter/material.dart';

import 'recipe_timer_dialog_result.dart';

class RecipeTimerDialog extends StatefulWidget {
  const RecipeTimerDialog({super.key, this.initialMinutes});

  final int? initialMinutes;

  @override
  State<RecipeTimerDialog> createState() => _RecipeTimerDialogState();
}

class _RecipeTimerDialogState extends State<RecipeTimerDialog> {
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
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add a timer'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Minutes'),
    ),
    actions: [
      if (widget.initialMinutes != null)
        TextButton(
          onPressed: () =>
              Navigator.pop(context, const RecipeTimerDialogResult.remove()),
          child: const Text('Remove timer'),
        ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final minutes = _positiveInteger(_controller.text);
          if (minutes != null) {
            Navigator.pop(context, RecipeTimerDialogResult.set(minutes));
          }
        },
        child: const Text('Save timer'),
      ),
    ],
  );
}
