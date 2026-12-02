import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/sheet_title_row.dart';
import '../../domain/recipe.dart';

/// What the long-press sheet can ask for.
enum RecipeAction { favourite, addToCollection, delete }

/// Long-press sheet for one recipe: the recipe's name, then its actions.
class RecipeActionsSheet extends StatelessWidget {
  const RecipeActionsSheet({required this.recipe, super.key});

  final Recipe recipe;

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String label,
    required RecipeAction action,
    Color? color,
  }) => Material(
    color: Colors.transparent,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 52,
      leading: Icon(icon, color: color),
      title: Text(label, style: color == null ? null : TextStyle(color: color)),
      onTap: () => Navigator.of(context, rootNavigator: true).pop(action),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SheetTitleRow(title: recipe.title),
      _row(
        context,
        icon: recipe.isFavourite ? Icons.favorite : Icons.favorite_border,
        label: recipe.isFavourite ? 'Remove from favourites' : 'Favourite',
        action: RecipeAction.favourite,
      ),
      _row(
        context,
        icon: Icons.folder_outlined,
        label: 'Add to collection',
        action: RecipeAction.addToCollection,
      ),
      _row(
        context,
        icon: Icons.delete_outline,
        label: 'Delete',
        action: RecipeAction.delete,
        color: AppColors.error,
      ),
    ],
  );
}
