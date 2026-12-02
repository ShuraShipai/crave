import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local_saved_link_store.dart';

final localSavedLinkStoreProvider = Provider<SavedLinkStore>(
  (ref) => LocalSavedLinkStore(SharedPreferencesAsync()),
);

final savedLinksProvider =
    AsyncNotifierProvider<SavedLinksController, List<String>>(
      SavedLinksController.new,
    );

enum SaveLinkResult { saved, alreadySaved }

class SavedLinksController extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() =>
      ref.read(localSavedLinkStoreProvider).readLinks();

  Future<SaveLinkResult> save(String link) async {
    final store = ref.read(localSavedLinkStoreProvider);
    final currentLinks = switch (state) {
      AsyncData<List<String>>(:final value) => value,
      _ => await store.readLinks(),
    };
    if (currentLinks.contains(link)) return SaveLinkResult.alreadySaved;

    final List<String> updatedLinks = [...currentLinks, link];
    try {
      await store.writeLinks(updatedLinks);
      state = AsyncData(updatedLinks);
      return SaveLinkResult.saved;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> remove(String link) async {
    final store = ref.read(localSavedLinkStoreProvider);
    final currentLinks = switch (state) {
      AsyncData<List<String>>(:final value) => value,
      _ => await store.readLinks(),
    };
    final updatedLinks = currentLinks.where((item) => item != link).toList();
    await store.writeLinks(updatedLinks);
    state = AsyncData(updatedLinks);
  }
}
