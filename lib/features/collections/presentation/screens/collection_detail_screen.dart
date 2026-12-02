import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/empty_state.dart';
import '../../../cookbook/presentation/widgets/recipe_row_with_actions.dart';
import '../widgets/add_recipe_to_collections_sheet.dart';
import '../../../../core/widgets/crave_round_button.dart';
import '../../../../core/widgets/sheet_title_row.dart';
import '../../../../core/widgets/show_crave_sheet.dart';
import '../../../cookbook/presentation/widgets/choice_sheet.dart';
import '../../../cookbook/presentation/widgets/wizard_back_button.dart';
import '../widgets/rename_collection_sheet.dart';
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
    final action = await showCraveSheet<String>(
      context,
      (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitleRow(title: collection.name),
          Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              onTap: () => Navigator.pop(sheetContext, 'rename'),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text(
                'Delete collection',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ),
        ],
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
    final name = await showCraveSheet<String>(
      context,
      (_) => RenameCollectionSheet(initialName: collection.name),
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
    final confirmed = await showCraveSheet<bool>(
      context,
      (_) => const ChoiceSheet<bool>(
        title: 'Delete collection?',
        message: 'Recipes stay in your cookbook.',
        choices: [SheetChoice('Delete collection', true)],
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
        decoration: BoxDecoration(
          color: context.colors.background,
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
        backgroundColor: context.colors.background,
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
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenHorizontalPadding,
              ),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    WizardBackButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      color: context.colors.textPrimary,
                    ),
                    const Spacer(),
                    CraveRoundButton(
                      icon: Icons.more_horiz,
                      tooltip: 'Collection options',
                      onPressed: () => _showOptions(context, ref, collection),
                    ),
                    const SizedBox(width: AppSpacing.element),
                    Transform.translate(
                      offset: const Offset(4, 0),
                      child: CraveRoundButton(
                        icon: Icons.add,
                        tooltip: 'Add recipe',
                        onPressed: () => _addRecipe(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.screenHorizontalPadding,
                  8,
                  AppDimensions.screenHorizontalPadding,
                  4,
                ),
                child: Text(
                  collection.name,
                  style: AppTypography.screenTitle.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.screenHorizontalPadding,
                  0,
                  AppDimensions.screenHorizontalPadding,
                  8,
                ),
                child: Text(
                  '${recipes.length} ${recipes.length == 1 ? 'recipe' : 'recipes'}',
                  style: AppTypography.body.copyWith(
                    color: context.colors.textSecondary,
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
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.screenHorizontalPadding,
                      ),
                      itemCount: recipes.length,
                      itemBuilder: (context, index) => RecipeRowWithActions(
                        recipe: recipes[index],
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed('/recipe', arguments: recipes[index].id),
                        onLongPress: () => showAddRecipeToCollectionsPicker(
                          context,
                          ref,
                          recipes[index].id,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
