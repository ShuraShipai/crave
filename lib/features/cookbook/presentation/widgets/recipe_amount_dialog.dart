import 'package:flutter/material.dart';

class RecipeAmountDialog extends StatefulWidget {
  const RecipeAmountDialog({
    super.key,
    required this.ingredientName,
    required this.initialAmount,
  });

  final String ingredientName;
  final String initialAmount;

  @override
  State<RecipeAmountDialog> createState() => _RecipeAmountDialogState();
}

class _RecipeAmountDialogState extends State<RecipeAmountDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialAmount,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Set the ${widget.ingredientName} amount'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(hintText: 'e.g. 200 g'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Save amount'),
      ),
    ],
  );
}
