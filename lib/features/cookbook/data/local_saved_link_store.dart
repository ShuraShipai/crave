import 'package:shared_preferences/shared_preferences.dart';

abstract interface class SavedLinkStore {
  Future<List<String>> readLinks();

  Future<void> writeLinks(List<String> links);
}

/// Stores saved recipe URLs using the platform's lightweight preferences store.
class LocalSavedLinkStore implements SavedLinkStore {
  LocalSavedLinkStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _storageKey = 'crave.saved_recipe_links';

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<String>> readLinks() async =>
      await _preferences.getStringList(_storageKey) ?? const [];

  @override
  Future<void> writeLinks(List<String> links) =>
      _preferences.setStringList(_storageKey, links);
}
