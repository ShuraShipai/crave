import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../cookbook/presentation/widgets/recipe_data.dart';

class AddRecipesToCollectionSheet extends StatefulWidget {
  const AddRecipesToCollectionSheet({
    required this.recipes,
    required this.selectedRecipeIds,
    super.key,
  });

  final List<Recipe> recipes;
  final Set<String> selectedRecipeIds;

  @override
  State<AddRecipesToCollectionSheet> createState() =>
      _AddRecipesToCollectionSheetState();
}

class _AddRecipesToCollectionSheetState
    extends State<AddRecipesToCollectionSheet> {
  late final Set<String> _selected = {...widget.selectedRecipeIds};

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Add recipes',
            style: AppTypography.headlineLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (widget.recipes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Add a recipe to your Cookbook first.'),
            )
          else
            Flexible(
              child: Material(
                color: Colors.transparent,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final recipe in widget.recipes)
                      CheckboxListTile(
                        value: _selected.contains(recipe.id),
                        title: Text(recipe.title),
                        subtitle: Text(recipe.category ?? ''),
                        onChanged: (checked) => setState(() {
                          if (checked == true) {
                            _selected.add(recipe.id);
                          } else {
                            _selected.remove(recipe.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    ),
  );
}
