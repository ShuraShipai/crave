import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/show_crave_sheet.dart';
import '../screens/collections_screen.dart';

Future<void> showAddRecipeToCollectionsPicker(
  BuildContext context,
  WidgetRef ref,
  String recipeId,
) async {
  final controller = ref.read(collectionsProvider.notifier);
  await controller.ensureLoaded();
  if (!context.mounted) return;
  final collections = ref.read(collectionsProvider);
  final result = await showCraveSheet<AddRecipeToCollectionsResult>(
    context,
    (_) => AddRecipeToCollectionsSheet(
      collections: collections,
      selectedCollectionIds: {
        for (final collection in collections)
          if (collection.recipeIds.contains(recipeId)) collection.id,
      },
    ),
  );
  if (result == null || !context.mounted) return;
  final selectedIds = {...result.collectionIds};
  for (final collection in collections) {
    final recipeIds = collection.recipeIds.toSet();
    if (selectedIds.contains(collection.id)) {
      recipeIds.add(recipeId);
    } else {
      recipeIds.remove(recipeId);
    }
    if (recipeIds.length != collection.recipeIds.length ||
        !collection.recipeIds.toSet().containsAll(recipeIds)) {
      await controller.setRecipeIds(collection.id, recipeIds);
    }
  }
  if (result.newCollectionName case final name?) {
    final created = await controller.create(name);
    if (created != null) await controller.addRecipe(created.id, recipeId);
  }
}

Future<void> showRecipeLongPressMenu(
  BuildContext context,
  WidgetRef ref,
  String recipeId,
) async {
  final action = await showCraveSheet<String>(
    context,
    (sheetContext) => Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.collections_bookmark_outlined),
        title: const Text('Add to collection'),
        onTap: () => Navigator.of(sheetContext, rootNavigator: true).pop('add'),
      ),
    ),
  );
  if (action == 'add' && context.mounted) {
    await showAddRecipeToCollectionsPicker(context, ref, recipeId);
  }
}

class AddRecipeToCollectionsResult {
  const AddRecipeToCollectionsResult({
    required this.collectionIds,
    this.newCollectionName,
  });

  final Set<String> collectionIds;
  final String? newCollectionName;
}

class AddRecipeToCollectionsSheet extends StatefulWidget {
  const AddRecipeToCollectionsSheet({
    required this.collections,
    required this.selectedCollectionIds,
    super.key,
  });

  final List<CollectionRecord> collections;
  final Set<String> selectedCollectionIds;

  @override
  State<AddRecipeToCollectionsSheet> createState() =>
      _AddRecipeToCollectionsSheetState();
}

class _AddRecipeToCollectionsSheetState
    extends State<AddRecipeToCollectionsSheet> {
  late final Set<String> _selected = {...widget.selectedCollectionIds};
  final _newName = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _newName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onSurface;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Add to collection',
              style: AppTypography.headlineLarge.copyWith(color: foreground),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.zero,
              itemCount: widget.collections.length,
              itemBuilder: (context, index) {
                final collection = widget.collections[index];
                final checked = _selected.contains(collection.id);
                return Semantics(
                  checked: checked,
                  button: true,
                  child: InkWell(
                    onTap: () => _toggle(collection.id, !checked),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              collection.name,
                              style: AppTypography.body.copyWith(
                                color: foreground,
                              ),
                            ),
                          ),
                          _CollectionCheck(selected: checked),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_creating)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _newName,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Collection name'),
                onChanged: (_) => setState(() {}),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => setState(() => _creating = true),
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  minimumSize: const Size(44, 48),
                ),
                icon: const Icon(Icons.add),
                label: const Text('New collection'),
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: _creating && _newName.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop(
                      AddRecipeToCollectionsResult(
                        collectionIds: _selected,
                        newCollectionName: _creating
                            ? _newName.text.trim()
                            : null,
                      ),
                    ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  void _toggle(String id, bool selected) => setState(() {
    if (selected) {
      _selected.add(id);
    } else {
      _selected.remove(id);
    }
  });
}

class _CollectionCheck extends StatelessWidget {
  const _CollectionCheck({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.secondary : Colors.transparent,
        border: Border.all(
          color: selected ? colors.secondary : colors.onSurfaceVariant,
          width: 2,
        ),
      ),
      child: selected
          ? Icon(Icons.check, size: 17, color: colors.onSecondary)
          : null,
    );
  }
}
