import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../search/search_screen.dart';
import '../widgets/empty_cookbook_illustration.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_data.dart';
import '../widgets/recipe_row_with_actions.dart';
import '../widgets/recent_recipe_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/swipe_hint.dart';
import '../widgets/todays_pick_card.dart';

class CookbookHomeScreen extends ConsumerStatefulWidget {
  const CookbookHomeScreen({
    this.onPasteLink,
    this.onAddAnotherWay,
    this.clock,
    this.onOpenRecipe,
    super.key,
  });
  final VoidCallback? onPasteLink;
  final VoidCallback? onAddAnotherWay;
  final DateTime Function()? clock;
  final ValueChanged<String>? onOpenRecipe;

  @override
  ConsumerState<CookbookHomeScreen> createState() => _CookbookHomeScreenState();
}

class _CookbookHomeScreenState extends ConsumerState<CookbookHomeScreen> {
  final _scrollController = ScrollController();
  final _listKey = GlobalKey();
  Recipe? _pick;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/search'),
        builder: (_) => const SearchScreen(),
      ),
    );
  }

  void _openRecipe(Recipe recipe) {
    if (widget.onOpenRecipe != null) {
      widget.onOpenRecipe!(recipe.id);
    } else {
      Navigator.of(context).pushNamed('/recipe', arguments: recipe.id);
    }
  }

  void _showAll() {
    final target = _listKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipesValue = ref.watch(recipesProvider);
    final now = (widget.clock ?? DateTime.now)();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: recipesValue.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Couldn’t load your recipes',
                    style: AppTypography.headlineMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.element),
                  Text(
                    'Check your connection and try again.',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(recipesProvider),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
          data: (recipes) => _buildContent(recipes, now),
        ),
      ),
    );
  }

  Widget _buildContent(List<Recipe> recipes, DateTime now) {
    if (recipes.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.screenHorizontalPadding,
          0,
          AppDimensions.screenHorizontalPadding,
          28,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(now),
            const SizedBox(height: 14),
            const EmptyCookbookIllustration(),
            const SizedBox(height: AppSpacing.large),
            EmptyState(
              title: 'Your kitchen is waiting',
              message: 'Add the first recipe you grew up with.',
              actionLabel: 'Add recipe',
              onAction: widget.onAddAnotherWay,
            ),
          ],
        ),
      );
    }
    _pick ??= recipes.first;
    final recent = recipes.take(4).toList();
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenHorizontalPadding,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _header(now),
              const SizedBox(height: 14),
              if (_pick != null)
                TodaysPickCard(
                  recipe: _pick!,
                  onTap: () => _openRecipe(_pick!),
                  onShuffle: () => setState(
                    () => _pick = chooseDifferentRecipe(recipes, _pick),
                  ),
                ),
              const SizedBox(height: 14),
              SectionHeader(
                title: 'Recently added',
                actionLabel: 'See all',
                onAction: _showAll,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 162,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recent.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) => RecentRecipeTile(
                    recipe: recent[index],
                    onTap: () => _openRecipe(recent[index]),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                key: _listKey,
                child: const SectionHeader(title: 'All recipes'),
              ),
              const SizedBox(height: 4),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenHorizontalPadding,
          ),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final recipe = recipes[index];
              return RecipeRowWithActions(
                recipe: recipe,
                onTap: () => _openRecipe(recipe),
              );
            }, childCount: recipes.length),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.screenHorizontalPadding,
            ),
            child: SwipeHint(),
          ),
        ),
      ],
    );
  }

  Widget _header(DateTime now) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 52,
        child: Align(
          alignment: Alignment.centerRight,
          child: IconButton.filledTonal(
            tooltip: 'Add recipe',
            onPressed: widget.onAddAnotherWay,
            icon: const Icon(Icons.add),
          ),
        ),
      ),
      Text(
        greetingForHour(now.hour),
        style: AppTypography.body.copyWith(color: AppColors.textSecondary),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 12),
        child: Text(
          'Cookbook',
          style: AppTypography.screenTitle.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
      _searchAffordance(),
    ],
  );

  Widget _searchAffordance() => InkWell(
    onTap: _openSearch,
    borderRadius: AppRadius.mediumShape,
    child: Container(
      height: AppDimensions.inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: AppRadius.mediumShape,
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.element),
          Text(
            'Search recipes or ingredients',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  );
}
