import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/collection_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/new_collection_sheet.dart';
import '../widgets/section_header.dart';

class CollectionRecord {
  const CollectionRecord({
    required this.id,
    required this.name,
    this.recipeIds = const [],
  });
  final String id;
  final String name;
  final List<String> recipeIds;
  CollectionRecord copyWith({String? name, List<String>? recipeIds}) =>
      CollectionRecord(
        id: id,
        name: name ?? this.name,
        recipeIds: recipeIds ?? this.recipeIds,
      );
}

class RecipeRecord {
  const RecipeRecord({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.thumbnailUrl,
  });
  final String id;
  final String name;
  final String subtitle;
  final String? thumbnailUrl;
}

final recipesProvider = Provider<List<RecipeRecord>>(
  (ref) => const [
    RecipeRecord(
      id: 'pancakes',
      name: 'Chocolate Pancakes',
      subtitle: 'Breakfast · 25 min',
    ),
    RecipeRecord(
      id: 'lemon-rice',
      name: 'Lemon Rice',
      subtitle: 'Lunch · 30 min',
    ),
    RecipeRecord(
      id: 'paneer',
      name: 'Pan-fried Paneer',
      subtitle: 'Dinner · 20 min',
    ),
  ],
);

final collectionsProvider =
    NotifierProvider<CollectionsController, List<CollectionRecord>>(
      CollectionsController.new,
    );

class CollectionsController extends Notifier<List<CollectionRecord>> {
  @override
  List<CollectionRecord> build() => const [
    CollectionRecord(
      id: 'brunch',
      name: 'Sunday brunch',
      recipeIds: [
        'pancakes',
        'lemon-rice',
        'paneer',
        'pancakes',
        'lemon-rice',
        'paneer',
      ],
    ),
    CollectionRecord(
      id: 'mum',
      name: 'Mum’s recipes',
      recipeIds: ['paneer', 'lemon-rice', 'pancakes', 'paneer'],
    ),
  ];

  void create(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = [
      ...state,
      CollectionRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
      ),
    ];
  }

  void rename(String id, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(name: trimmed) else item,
    ];
  }

  void delete(String id) =>
      state = state.where((item) => item.id != id).toList();

  void addRecipe(String id, String recipeId) {
    state = [
      for (final item in state)
        if (item.id == id && !item.recipeIds.contains(recipeId))
          item.copyWith(recipeIds: [...item.recipeIds, recipeId])
        else
          item,
    ];
  }
}

final collectionRecipesProvider = Provider.family<List<RecipeRecord>, String>((
  ref,
  collectionId,
) {
  final collection = ref
      .watch(collectionsProvider)
      .where((item) => item.id == collectionId)
      .firstOrNull;
  if (collection == null) return const [];
  final recipes = ref.watch(recipesProvider);
  return [
    for (final id in collection.recipeIds)
      for (final recipe in recipes)
        if (recipe.id == id) recipe,
  ];
});

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  Future<void> _createCollection(BuildContext context, WidgetRef ref) async {
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NewCollectionSheet(),
    );
    if (name != null && name.trim().isNotEmpty) {
      ref.read(collectionsProvider.notifier).create(name.trim());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
              child: Row(
                children: [
                  const Expanded(child: SectionHeader('Collections')),
                  IconButton(
                    tooltip: 'New collection',
                    onPressed: () => _createCollection(context, ref),
                    icon: const Icon(
                      Icons.add,
                      size: 26,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: collections.isEmpty
                  ? const EmptyState(
                      title: 'No collections yet',
                      message: 'Create a collection to keep recipes together.',
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 18,
                            childAspectRatio: .72,
                          ),
                      itemCount: collections.length,
                      itemBuilder: (context, index) {
                        final item = collections[index];
                        final recipes = ref.watch(
                          collectionRecipesProvider(item.id),
                        );
                        return CollectionCard(
                          name: item.name,
                          count: item.recipeIds.length,
                          coverUrl: recipes.isEmpty
                              ? null
                              : recipes.first.thumbnailUrl,
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed('/collection', arguments: item.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
