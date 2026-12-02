import '../../../../core/theme/crave_colors.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/recipes_provider.dart';
import '../../../collections/presentation/widgets/add_recipe_to_collections_sheet.dart';
import '../widgets/screen_back_leading.dart';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({required this.recipeId, super.key});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    backgroundColor: context.colors.background,
    appBar: AppBar(
      leadingWidth: ScreenBackLeading.width,
      leading: const ScreenBackLeading(),
      title: const Text('Recipe'),
      actions: [
        IconButton(
          tooltip: 'Add to collection',
          onPressed: () =>
              showAddRecipeToCollectionsPicker(context, ref, recipeId),
          icon: const Icon(Icons.collections_bookmark_outlined),
        ),
      ],
    ),
    body: ref
        .watch(recipesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Could not load this recipe.')),
          data: (recipes) {
            final matches = recipes.where((recipe) => recipe.id == recipeId);
            if (matches.isEmpty) {
              return const Center(
                child: Text('This recipe is no longer available.'),
              );
            }
            final recipe = matches.first;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (recipe.imagePath != null &&
                    File(recipe.imagePath!).existsSync())
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(recipe.imagePath!),
                      height: 240,
                      fit: BoxFit.contain,
                    ),
                  ),
                if (recipe.imagePath != null)
                  const SizedBox(height: AppSpacing.element),
                Text(
                  recipe.title,
                  style: AppTypography.screenTitle.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
                if (recipe.category != null ||
                    recipe.durationMinutes != null ||
                    recipe.portions != null) ...[
                  const SizedBox(height: AppSpacing.xSmall),
                  Text(
                    [
                      if (recipe.category != null) recipe.category!,
                      if (recipe.durationMinutes != null)
                        '${recipe.durationMinutes} min',
                      if (recipe.portions != null)
                        '${recipe.portions} ${recipe.yieldUnit ?? 'servings'}',
                    ].join(' · '),
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.section),
                Text(
                  'Ingredients',
                  style: AppTypography.headlineMedium.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.element),
                if (recipe.ingredients.isEmpty)
                  Text(
                    'No ingredients added.',
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  )
                else
                  ...recipe.ingredients.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.compact,
                      ),
                      child: Text(
                        '•  $item',
                        style: AppTypography.body.copyWith(
                          color: context.colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.section),
                Text(
                  'Method',
                  style: AppTypography.headlineMedium.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.element),
                if (recipe.method.isEmpty)
                  Text(
                    'No method added.',
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  )
                else
                  ...recipe.method.indexed.map((entry) {
                    final timer = entry.$1 < recipe.methodTimersMinutes.length
                        ? recipe.methodTimersMinutes[entry.$1]
                        : null;
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.element,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.$1 + 1}.  ${entry.$2}',
                            style: AppTypography.body.copyWith(
                              color: context.colors.textPrimary,
                            ),
                          ),
                          if (timer != null) ...[
                            const SizedBox(height: AppSpacing.xSmall),
                            Chip(
                              avatar: const Icon(Icons.timer_outlined),
                              label: Text('$timer min timer'),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            );
          },
        ),
  );
}
