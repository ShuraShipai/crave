import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_title_row.dart';
import 'pill_button.dart';

/// Sheet content asking for the amount of one ingredient.
class RecipeAmountSheet extends StatefulWidget {
  const RecipeAmountSheet({
    super.key,
    required this.ingredientName,
    required this.initialAmount,
  });

  final String ingredientName;
  final String initialAmount;

  @override
  State<RecipeAmountSheet> createState() => _RecipeAmountSheetState();
}

class _RecipeAmountSheetState extends State<RecipeAmountSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialAmount,
  );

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
      SheetTitleRow(title: 'Set the ${widget.ingredientName} amount'),
      const SizedBox(height: 14),
      TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'e.g. 200 g'),
      ),
      const SizedBox(height: 14),
      PillButton(
        label: 'Save amount',
        onPressed: () => Navigator.pop(context, _controller.text),
      ),
    ],
  );
}
