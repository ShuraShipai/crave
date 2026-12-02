import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../cookbook/presentation/widgets/empty_state.dart';
import '../cookbook/application/recipes_provider.dart';
import '../cookbook/domain/recipe.dart';
import '../cookbook/domain/recipe_list_rules.dart';
import '../cookbook/presentation/widgets/recipe_row_with_actions.dart';

const recentSearchesKey = 'crave.recent_searches';

class RecentSearchStore {
  RecentSearchStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences,
      readOverride = null,
      writeOverride = null;
  RecentSearchStore.forTesting({
    required this.readOverride,
    required this.writeOverride,
  }) : _preferences = null;
  final SharedPreferencesAsync? _preferences;
  final Future<List<String>> Function()? readOverride;
  final Future<void> Function(List<String>)? writeOverride;
  Future<List<String>> read() async => readOverride != null
      ? await readOverride!()
      : await (_preferences ?? SharedPreferencesAsync()).getStringList(
              recentSearchesKey,
            ) ??
            [];
  Future<List<String>> add(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return read();
    final current = await read();
    final next = [
      normalized,
      ...current.where(
        (item) => item.toLowerCase() != normalized.toLowerCase(),
      ),
    ].take(5).toList();
    if (writeOverride != null) {
      await writeOverride!(next);
    } else {
      await (_preferences ?? SharedPreferencesAsync()).setStringList(
        recentSearchesKey,
        next,
      );
    }
    return next;
  }
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({this.store, this.onOpenRecipe, super.key});
  final RecentSearchStore? store;
  final ValueChanged<String>? onOpenRecipe;
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final RecentSearchStore _store;
  List<String> _recents = [];
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _store = widget.store ?? RecentSearchStore();
    _loadRecents();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  Future<void> _loadRecents() async {
    try {
      final recent = await _store.read();
      if (mounted) setState(() => _recents = recent);
    } catch (_) {}
  }

  Future<void> _save(String value) async {
    try {
      final recent = await _store.add(value);
      if (mounted) setState(() => _recents = recent);
    } catch (_) {}
  }

  void _openRecipe(Recipe recipe) {
    _save(_controller.text);
    if (widget.onOpenRecipe != null) {
      widget.onOpenRecipe!(recipe.id);
    } else {
      Navigator.of(context).pushNamed('/recipe', arguments: recipe.id);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncRecipes = ref.watch(recipesProvider);
    final query = _controller.text;
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.screenHorizontalPadding,
            4,
            AppDimensions.screenHorizontalPadding,
            AppSpacing.medium,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: AppDimensions.inputHeight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.medium,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: AppRadius.mediumShape,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.element),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onChanged: (_) => setState(() {}),
                              onSubmitted: _save,
                              decoration: InputDecoration(
                                hintText: 'Search recipes or ingredients',
                                hintStyle: AppTypography.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (query.isNotEmpty)
                            IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                                _focusNode.requestFocus();
                              },
                              icon: const Icon(Icons.close, size: 18),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.element),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      'Cancel',
                      style: AppTypography.bodyEmphasized.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: asyncRecipes.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text(
                      'Couldn’t load recipes. Try again.',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  data: (recipes) => _results(recipes, query),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _results(List<Recipe> recipes, String query) {
    final results = filterRecipes(recipes, query);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: 14),
      children: [
        if (_recents.isNotEmpty) ...[
          Text(
            'Recent',
            style: AppTypography.bodyEmphasized.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          for (final item in _recents)
            InkWell(
              onTap: () {
                _controller.text = item;
                _controller.selection = TextSelection.collapsed(
                  offset: item.length,
                );
                setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.medium),
                    Text(
                      item,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (query.trim().isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              '${results.length} ${results.length == 1 ? 'recipe' : 'recipes'}',
              style: AppTypography.headlineMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (results.isEmpty)
            const EmptyState(
              title: 'No recipes found',
              message: 'Try another recipe name or ingredient.',
            ),
          for (final recipe in results)
            RecipeRowWithActions(
              recipe: recipe,
              onTap: () => _openRecipe(recipe),
            ),
        ],
      ],
    );
  }
}
