import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Recipes that were just swiped away and should leave the list at once,
/// before the saved copy has finished updating on disk.
class HiddenRecipeIds extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void hide(String id) => state = {...state, id};

  void show(String id) => state = {...state}..remove(id);
}

final hiddenRecipeIdsProvider = NotifierProvider<HiddenRecipeIds, Set<String>>(
  HiddenRecipeIds.new,
);
