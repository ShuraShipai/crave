import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_row_with_actions.dart';
import '../widgets/rename_collection_dialog.dart';
import 'collections_screen.dart';

class CollectionDetailScreen extends ConsumerWidget {
  const CollectionDetailScreen({required this.collectionId, super.key});

  final String collectionId;

  Future<void> _showOptions(
    BuildContext context,
    WidgetRef ref,
    CollectionRecord collection,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.sheetShape,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                collection.name,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Material(
              color: AppColors.background,
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Rename'),
                onTap: () => Navigator.pop(sheetContext, 'rename'),
              ),
            ),
            Material(
              color: AppColors.background,
              child: ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Delete collection',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () => Navigator.pop(sheetContext, 'delete'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Recipes stay in your cookbook.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'rename') {
      await _rename(context, ref, collection);
      return;
    }
    if (action == 'delete') {
      await _delete(context, ref, collection);
    }
  }

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    CollectionRecord collection,
  ) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => RenameCollectionDialog(initialName: collection.name),
    );
    if (name != null && name.trim().isNotEmpty) {
      ref.read(collectionsProvider.notifier).rename(collection.id, name.trim());
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    CollectionRecord collection,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete collection?'),
        content: const Text('Recipes stay in your cookbook.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete collection'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(collectionsProvider.notifier).delete(collection.id);
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _addRecipe(
    BuildContext context,
    WidgetRef ref,
    List<RecipeRecord> candidates,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.sheetShape,
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add a recipe',
                style: AppTypography.headlineLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              if (candidates.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('All cookbook recipes are already here.'),
                ),
              for (final recipe in candidates)
                Material(
                  color: AppColors.background,
                  child: ListTile(
                    title: Text(recipe.name),
                    subtitle: Text(recipe.subtitle),
                    onTap: () => Navigator.pop(sheetContext, recipe.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) {
      ref.read(collectionsProvider.notifier).addRecipe(collectionId, chosen);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref
        .watch(collectionsProvider)
        .where((item) => item.id == collectionId)
        .firstOrNull;
    if (collection == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: SizedBox.shrink(),
      );
    }
    final recipes = ref.watch(collectionRecipesProvider(collectionId));
    final allRecipes = ref.watch(recipesProvider);
    final candidates = allRecipes
        .where((recipe) => !collection.recipeIds.contains(recipe.id))
        .toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.chevron_left, size: 28),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Collection options',
                    onPressed: () => _showOptions(context, ref, collection),
                    icon: const Icon(Icons.more_horiz),
                  ),
                  IconButton(
                    tooltip: 'Add recipe',
                    onPressed: () => _addRecipe(context, ref, candidates),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                child: Text(
                  collection.name,
                  style: AppTypography.screenTitle.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  '${collection.recipeIds.length} ${collection.recipeIds.length == 1 ? 'recipe' : 'recipes'}',
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: recipes.isEmpty
                  ? const EmptyState(
                      title: 'No recipes here yet',
                      message: 'Add recipes from your cookbook.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: recipes.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.divider),
                      itemBuilder: (context, index) => RecipeRowWithActions(
                        title: recipes[index].name,
                        subtitle: recipes[index].subtitle,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed('/recipe', arguments: recipes[index].id),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
