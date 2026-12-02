import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import 'ingredient_entry_controllers.dart';
import 'recipe_wizard_theme.dart';

/// One ingredient line in wizard step 1, drawn like design 14: drag handle,
/// bold amount, name, thin divider. The fields have no boxes.
class IngredientEditRow extends StatelessWidget {
  const IngredientEditRow({
    required this.index,
    required this.controllers,
    required this.onRemove,
    super.key,
  });

  final int index;
  final IngredientEntryControllers controllers;
  final VoidCallback onRemove;

  InputDecoration _decoration(String hint, Color muted) => InputDecoration(
    filled: false,
    isDense: true,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    contentPadding: EdgeInsets.zero,
    hintText: hint,
    hintStyle: AppTypography.bodyLarge.copyWith(color: muted),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = RecipeWizardTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.drag_handle, size: 20, color: tokens.muted),
            ),
          ),
          // Wide enough for "1 1/2 cups"; design 14 only shows bare numbers.
          SizedBox(
            width: 104,
            child: TextField(
              controller: controllers.amount,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: tokens.ink,
              ),
              decoration: _decoration('Amount', tokens.muted),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controllers.name,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              style: AppTypography.bodyLarge.copyWith(color: tokens.ink),
              decoration: _decoration('Ingredient', tokens.muted),
            ),
          ),
          IconButton(
            tooltip: 'Remove ingredient',
            onPressed: onRemove,
            icon: Icon(Icons.close, size: 20, color: tokens.muted),
          ),
        ],
      ),
    );
  }
}
