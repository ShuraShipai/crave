import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/recipe.dart';
import 'swipe_action_circle.dart';

/// Wraps a recipe row so it can be swiped: right to heart it, left to delete.
/// Hearting springs the row back. Deleting slides it away; the screen shows
/// an Undo bar.
class RecipeSwipeRow extends StatelessWidget {
  const RecipeSwipeRow({
    required this.recipe,
    required this.onFavourite,
    required this.onDelete,
    required this.child,
    super.key,
  });

  final Recipe recipe;
  final VoidCallback onFavourite;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey('swipe-${recipe.id}'),
    background: Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: SwipeActionCircle(
          icon: recipe.isFavourite ? Icons.favorite : Icons.favorite_border,
          color: context.colors.success,
        ),
      ),
    ),
    secondaryBackground: const Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.only(right: 8),
        child: SwipeActionCircle(
          icon: Icons.delete_outline,
          color: AppColors.error,
        ),
      ),
    ),
    confirmDismiss: (direction) async {
      if (direction == DismissDirection.startToEnd) {
        onFavourite();
        return false;
      }
      return true;
    },
    onDismissed: (_) => onDelete(),
    child: child,
  );
}
