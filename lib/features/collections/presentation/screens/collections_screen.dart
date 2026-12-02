import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/collection_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/new_collection_sheet.dart';
import '../widgets/section_header.dart';
import '../../../cookbook/application/recipes_provider.dart' as cookbook;
import '../../../cookbook/domain/recipe.dart' as cookbook;

class CollectionRecord {
  const CollectionRecord({
    required this.id,
    required this.name,
    this.recipeIds = const [],
    this.categorySyncComplete = false,
  });
  final String id;
  final String name;
  final List<String> recipeIds;
  final bool categorySyncComplete;
  CollectionRecord copyWith({
    String? name,
    List<String>? recipeIds,
    bool? categorySyncComplete,
  }) => CollectionRecord(
    id: id,
    name: name ?? this.name,
    recipeIds: recipeIds ?? this.recipeIds,
    categorySyncComplete: categorySyncComplete ?? this.categorySyncComplete,
  );
}

extension CollectionRecipeDisplay on cookbook.Recipe {
  String get name => title;
  String get subtitle => [
    ?category,
    if (durationMinutes != null) '$durationMinutes min',
  ].join(' · ');
  String? get thumbnailUrl => sourceImageUrl;
}

abstract interface class CollectionStore {
  Future<List<CollectionRecord>> read();
  Future<void> write(List<CollectionRecord> collections);
}

class LocalCollectionStore implements CollectionStore {
  LocalCollectionStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();
  static const _key = 'crave.collections';
  final SharedPreferencesAsync _preferences;

  @override
  Future<List<CollectionRecord>> read() async =>
      (await _preferences.getStringList(_key) ?? const <String>[]).map((row) {
        final json = jsonDecode(row) as Map<String, dynamic>;
        return CollectionRecord(
          id: json['id'] as String,
          name: json['name'] as String,
          recipeIds: (json['recipeIds'] as List<dynamic>? ?? const [])
              .cast<String>(),
          categorySyncComplete: json['categorySyncComplete'] as bool? ?? false,
        );
      }).toList();

  @override
  Future<void> write(List<CollectionRecord> collections) =>
      _preferences.setStringList(
        _key,
        collections
            .map(
              (item) => jsonEncode({
                'id': item.id,
                'name': item.name,
                'recipeIds': item.recipeIds,
                'categorySyncComplete': item.categorySyncComplete,
              }),
            )
            .toList(),
      );
}

final collectionStoreProvider = Provider<CollectionStore>(
  (ref) => LocalCollectionStore(),
);

final collectionsProvider =
    NotifierProvider<CollectionsController, List<CollectionRecord>>(
      CollectionsController.new,
    );

class CollectionsController extends Notifier<List<CollectionRecord>> {
  Future<void>? _loadFuture;
  bool _loaded = false;

  bool get isLoaded => _loaded;

  @override
  List<CollectionRecord> build() {
    _loadFuture = _loadPersistedCollections();
    return const [];
  }

  Future<void> _loadPersistedCollections() async {
    var collections = await ref.read(collectionStoreProvider).read();
    if (collections.any((collection) => !collection.categorySyncComplete)) {
      try {
        final recipes = await ref.read(cookbook.recipesProvider.future);
        collections = [
          for (final collection in collections)
            if (!collection.categorySyncComplete)
              collection.copyWith(
                recipeIds: _recipeIdsForCollection(collection, recipes),
                categorySyncComplete: true,
              )
            else
              collection,
        ];
        await ref.read(collectionStoreProvider).write(collections);
      } catch (_) {
        // Leave the sync flag false so a later load can retry the migration.
      }
    }
    _loaded = true;
    state = collections;
  }

  Future<void> ensureLoaded() async {
    final loading = _loadFuture;
    if (loading != null) await loading;
  }

  Future<void> _persist(List<CollectionRecord> value) =>
      ref.read(collectionStoreProvider).write(value);

  Future<CollectionRecord?> create(String name) async {
    await ensureLoaded();
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final recipes = await ref.read(cookbook.recipesProvider.future);
    final created = CollectionRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
      recipeIds: _recipeIdsForCollectionName(trimmed, recipes),
      categorySyncComplete: true,
    );
    state = [...state, created];
    await _persist(state);
    return created;
  }

  Future<void> rename(String id, String name) async {
    await ensureLoaded();
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(name: trimmed) else item,
    ];
    await _persist(state);
  }

  Future<void> delete(String id) async {
    await ensureLoaded();
    state = state.where((item) => item.id != id).toList();
    await _persist(state);
  }

  Future<void> addRecipe(String id, String recipeId) async {
    await ensureLoaded();
    state = [
      for (final item in state)
        if (item.id == id && !item.recipeIds.contains(recipeId))
          item.copyWith(recipeIds: [...item.recipeIds, recipeId])
        else
          item,
    ];
    await _persist(state);
  }

  Future<void> addRecipeToMatchingCollection(
    String? category,
    String recipeId,
  ) async {
    if (category == null || category.trim().isEmpty) return;
    await ensureLoaded();
    final matchingIds = state
        .where(
          (collection) =>
              _collectionCategoryKey(collection.name) ==
              _collectionCategoryKey(category),
        )
        .map((collection) => collection.id)
        .toList();
    for (final id in matchingIds) {
      await addRecipe(id, recipeId);
    }
  }

  Future<void> setRecipeIds(String id, Iterable<String> recipeIds) async {
    await ensureLoaded();
    final uniqueIds = recipeIds.toSet().toList();
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(recipeIds: uniqueIds) else item,
    ];
    await _persist(state);
  }
}

List<String> _recipeIdsForCollection(
  CollectionRecord collection,
  List<cookbook.Recipe> recipes,
) => _recipeIdsForCollectionName(
  collection.name,
  recipes,
  existing: collection.recipeIds,
);

List<String> _recipeIdsForCollectionName(
  String collectionName,
  List<cookbook.Recipe> recipes, {
  Iterable<String> existing = const [],
}) {
  final categoryKey = _collectionCategoryKey(collectionName);
  return {
    ...existing,
    for (final recipe in recipes)
      if (_collectionCategoryKey(recipe.category ?? '') == categoryKey)
        recipe.id,
  }.toList();
}

String _collectionCategoryKey(String value) {
  final normalized = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp("['’]"), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
  final words = normalized.split(RegExp(r'\s+'));
  if (words.isNotEmpty && words.last == 'recipes') {
    words[words.length - 1] = 'recipe';
  }
  return words.join(' ');
}

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  Future<void> _createCollection(BuildContext context, WidgetRef ref) async {
    final name = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NewCollectionSheet(),
    );
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(collectionsProvider.notifier).create(name.trim());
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
                        final recipeSet =
                            ref.watch(cookbook.recipesProvider).asData?.value ??
                            const <cookbook.Recipe>[];
                        final recipes = recipeSet
                            .where(
                              (recipe) => item.recipeIds.contains(recipe.id),
                            )
                            .toList();
                        return CollectionCard(
                          name: item.name,
                          count: recipes.length,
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
