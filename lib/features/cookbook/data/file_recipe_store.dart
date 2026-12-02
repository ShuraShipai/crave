import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../domain/recipe.dart';
import 'recipe_json_codec.dart';
import 'recipe_store.dart';

/// Saves each recipe as its own small JSON file in the app's documents folder.
///
/// Why files: a recipe is a document, there are not millions of them, and a
/// file per recipe means saving or editing one recipe can never damage
/// another. Each write goes to a temporary file first and is then renamed over
/// the real one, so a crash or power loss mid-save leaves the old copy intact.
/// The documents folder is included in iOS device and iCloud backups.
///
/// If [legacy] is given, recipes saved by the older store are copied across
/// the first time this store is used. The legacy data is never deleted.
class FileRecipeStore implements RecipeStore {
  FileRecipeStore({
    Future<Directory> Function()? directory,
    Future<Directory> Function()? documentsDirectory,
    this.legacy,
  }) : _directory = directory ?? _defaultDirectory,
       _documents = documentsDirectory ?? getApplicationDocumentsDirectory;

  static const migrationMarkerName = '.migrated_from_legacy';

  final RecipeStore? legacy;
  final Future<Directory> Function() _directory;
  final Future<Directory> Function() _documents;

  static const _imageFolder = 'recipe_images';

  Future<void> _queue = Future.value();
  Future<void>? _migration;

  static Future<Directory> _defaultDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}/recipes');
  }

  /// Runs [action] after every earlier store action has finished, so two
  /// saves can never overlap.
  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<Directory> _ready() async {
    final directory = await _directory();
    await directory.create(recursive: true);
    _migration ??= _migrateLegacy(directory);
    await _migration;
    return directory;
  }

  Future<void> _migrateLegacy(Directory directory) async {
    final source = legacy;
    if (source == null) return;
    final marker = File('${directory.path}/$migrationMarkerName');
    if (await marker.exists()) return;
    try {
      final old = await source.read();
      for (final recipe in old) {
        // A recipe already saved here is newer than the legacy copy.
        if (!await _fileFor(directory, recipe.id).exists()) {
          await _write(directory, recipe);
        }
      }
      await marker.writeAsString('done', flush: true);
    } catch (_) {
      // Leave the marker off so the next start tries again. The legacy data
      // is untouched either way.
      _migration = null;
    }
  }

  /// Cover photos are saved under Documents/recipe_images. iOS can change the
  /// full path of the Documents folder (app update, restore from backup), so
  /// only the part after Documents is stored.
  static String? _toStoredImagePath(String? path, String documents) {
    if (path == null) return null;
    if (path.startsWith('$documents/')) {
      return path.substring(documents.length + 1);
    }
    final marker = '/$_imageFolder/';
    final at = path.lastIndexOf(marker);
    if (path.startsWith('/') && at >= 0) return path.substring(at + 1);
    return path;
  }

  /// Rebuilds the full path under the current Documents folder. A full path
  /// saved by an older version whose folder has moved is repaired the same way.
  static Recipe _withResolvedImage(Recipe recipe, String documents) {
    final path = recipe.imagePath;
    if (path == null) return recipe;
    String? resolved;
    if (!path.startsWith('/')) {
      resolved = '$documents/$path';
    } else if (!File(path).existsSync()) {
      final marker = '/$_imageFolder/';
      final at = path.lastIndexOf(marker);
      if (at >= 0) resolved = '$documents${path.substring(at)}';
    }
    return resolved == null ? recipe : recipe.withImagePath(resolved);
  }

  File _fileFor(Directory directory, String id) {
    final safe = id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return File('${directory.path}/$safe.json');
  }

  Future<void> _write(Directory directory, Recipe recipe) async {
    final target = _fileFor(directory, recipe.id);
    final temporary = File('${target.path}.tmp');
    final documents = (await _documents()).path;
    final json = RecipeJsonCodec.toJson(recipe);
    json['imagePath'] = _toStoredImagePath(recipe.imagePath, documents);
    await temporary.writeAsString(jsonEncode(json), flush: true);
    await temporary.rename(target.path);
  }

  @override
  Future<List<Recipe>> read() => _serialized(() async {
    final directory = await _ready();
    final documents = (await _documents()).path;
    final recipes = <Recipe>[];
    await for (final entry in directory.list()) {
      if (entry is! File || !entry.path.endsWith('.json')) continue;
      try {
        final json = jsonDecode(await entry.readAsString());
        final recipe = RecipeJsonCodec.fromJson(json as Map<String, dynamic>);
        recipes.add(_withResolvedImage(recipe, documents));
      } catch (_) {
        // A damaged file is skipped and left on disk, never deleted, so it
        // can still be recovered by hand.
      }
    }
    // Oldest first, matching the order the earlier store returned.
    recipes.sort((a, b) {
      final byLength = a.id.length.compareTo(b.id.length);
      return byLength != 0 ? byLength : a.id.compareTo(b.id);
    });
    return recipes;
  });

  /// Adds the recipe, or replaces the saved one with the same id.
  @override
  Future<void> save(Recipe recipe) => _serialized(() async {
    final directory = await _ready();
    await _write(directory, recipe);
  });

  @override
  Future<void> delete(String recipeId) => _serialized(() async {
    final directory = await _ready();
    final file = _fileFor(directory, recipeId);
    if (await file.exists()) await file.delete();
  });
}
