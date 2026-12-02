import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/widgets/crave_round_button.dart';
import '../widgets/collection_card.dart';
import '../widgets/empty_state.dart';
import '../../../../core/widgets/show_crave_sheet.dart';
import '../widgets/new_collection_sheet.dart';
import '../widgets/section_header.dart';
import '../../../cookbook/application/recipes_provider.dart' as cookbook;
import '../../../cookbook/domain/recipe.dart' as cookbook;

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

extension CollectionRecipeDisplay on cookbook.Recipe {
  String get name => title;
  String get subtitle => [
    ?category,
    if (durationMinutes != null) '$durationMinutes min',
  ].join(' · ');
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
    final collections = await ref.read(collectionStoreProvider).read();
    _loaded = true;
    state = collections;
  }

  Future<void> ensureLoaded() async {
    final loading = _loadFuture;
    if (loading != null) await loading;
  }

  Future<void> _persist(List<CollectionRecord> value) =>
      ref.read(collectionStoreProvider).write(value);

  /// Makes a new, empty collection. Recipes join a collection only when the
  /// user adds them (see the Add to collection picker); a recipe's category
  /// text never links it to a collection.
  Future<CollectionRecord?> create(String name) async {
    await ensureLoaded();
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final created = CollectionRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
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

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  Future<void> _createCollection(BuildContext context, WidgetRef ref) async {
    final name = await showCraveSheet<String>(
      context,
      (_) => const NewCollectionSheet(),
    );
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(collectionsProvider.notifier).create(name.trim());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenHorizontalPadding,
                0,
                AppDimensions.screenHorizontalPadding,
                12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 52,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Transform.translate(
                        offset: const Offset(4, 0),
                        child: CraveRoundButton(
                          icon: Icons.add,
                          tooltip: 'New collection',
                          onPressed: () => _createCollection(context, ref),
                        ),
                      ),
                    ),
                  ),
                  const SectionHeader('Collections'),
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
                            mainAxisExtent: 222,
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
                          coverImagePath: recipes.isEmpty
                              ? null
                              : recipes.first.imagePath,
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
