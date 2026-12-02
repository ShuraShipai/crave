import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_row_with_actions.dart';
import '../widgets/rename_collection_dialog.dart';
import '../widgets/add_recipes_to_collection_sheet.dart';
import 'collections_screen.dart';
import '../../../cookbook/application/recipes_provider.dart' as cookbook;
import '../../../cookbook/domain/recipe.dart' as cookbook;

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
      await ref
          .read(collectionsProvider.notifier)
          .rename(collection.id, name.trim());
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
      await ref.read(collectionsProvider.notifier).delete(collection.id);
      if (!context.mounted) return;
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _addRecipe(BuildContext context, WidgetRef ref) async {
    final allRecipes = await ref.read(cookbook.recipesProvider.future);
    if (!context.mounted) return;
    await ref.read(collectionsProvider.notifier).ensureLoaded();
    if (!context.mounted) return;
    final collection = ref
        .read(collectionsProvider)
        .where((item) => item.id == collectionId)
        .firstOrNull;
    if (collection == null) return;
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .78,
        ),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.sheetShape,
        ),
        child: AddRecipesToCollectionSheet(
          recipes: allRecipes,
          selectedRecipeIds: collection.recipeIds.toSet(),
        ),
      ),
    );
    if (selected != null) {
      await ref
          .read(collectionsProvider.notifier)
          .setRecipeIds(collectionId, selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    final controller = ref.read(collectionsProvider.notifier);
    final collection = collections
        .where((item) => item.id == collectionId)
        .firstOrNull;
    if (collection == null) {
      if (controller.isLoaded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        });
      }
      return Scaffold(
        backgroundColor: AppColors.background,
        body: controller.isLoaded
            ? const SizedBox.shrink()
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final allRecipes =
        ref.watch(cookbook.recipesProvider).asData?.value ??
        const <cookbook.Recipe>[];
    final recipes = allRecipes
        .where((recipe) => collection.recipeIds.contains(recipe.id))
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
                    onPressed: () => _addRecipe(context, ref),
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
                  '${recipes.length} ${recipes.length == 1 ? 'recipe' : 'recipes'}',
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
                        title: recipes[index].title,
                        subtitle: [
                          if (recipes[index].category != null)
                            recipes[index].category!,
                          if (recipes[index].durationMinutes != null)
                            '${recipes[index].durationMinutes} min',
                        ].join(' · '),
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
