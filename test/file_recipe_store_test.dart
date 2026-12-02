import 'dart:io';

import 'package:crave/features/cookbook/data/file_recipe_store.dart';
import 'package:crave/features/cookbook/data/local_recipe_store.dart';
import 'package:crave/features/cookbook/data/recipe_store.dart';
import 'package:crave/features/cookbook/domain/recipe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Recipe _recipe(String id, String title, {int? minutes}) => Recipe(
  id: id,
  title: title,
  ingredients: const ['200 g flour', '2 eggs'],
  method: const ['Whisk', 'Fry'],
  methodTimersMinutes: const [null, 10],
  durationMinutes: minutes,
);

class _FakeLegacyStore implements RecipeStore {
  _FakeLegacyStore(this.recipes);
  final List<Recipe> recipes;
  @override
  Future<List<Recipe>> read() async => recipes;
  @override
  Future<void> save(Recipe recipe) async => recipes.add(recipe);
  @override
  Future<void> delete(String recipeId) async {}
}

Recipe _withPhoto(String id, String path) => Recipe(
  id: id,
  title: 'Photo $id',
  ingredients: const ['x'],
  imagePath: path,
);

void main() {
  late Directory dir;
  late Directory docs;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('crave_docs_');
    dir = Directory('${docs.path}/recipes');
  });
  tearDown(() async {
    if (await docs.exists()) await docs.delete(recursive: true);
  });

  FileRecipeStore store({RecipeStore? legacy}) => FileRecipeStore(
    directory: () async => dir,
    documentsDirectory: () async => docs,
    legacy: legacy,
  );

  test('saves and reads recipes back, oldest first', () async {
    final s = store();
    await s.save(_recipe('200', 'Second'));
    await s.save(_recipe('100', 'First'));
    final all = await s.read();
    expect(all.map((r) => r.title), ['First', 'Second']);
    expect(all.last.methodTimersMinutes, [null, 10]);
  });

  test('saving the same id edits in place, no duplicate', () async {
    final s = store();
    await s.save(_recipe('1', 'Pancakes'));
    await s.save(_recipe('1', 'Chocolate pancakes', minutes: 25));
    final all = await s.read();
    expect(all, hasLength(1));
    expect(all.single.title, 'Chocolate pancakes');
    expect(all.single.durationMinutes, 25);
  });

  test('delete removes only that recipe', () async {
    final s = store();
    await s.save(_recipe('1', 'A'));
    await s.save(_recipe('2', 'B'));
    await s.delete('1');
    expect((await s.read()).map((r) => r.id), ['2']);
  });

  test('a new store instance sees what an earlier one saved', () async {
    await store().save(_recipe('1', 'Lemon rice'));
    expect((await store().read()).single.title, 'Lemon rice');
  });

  test('a damaged file is skipped and kept, others still load', () async {
    final s = store();
    await s.save(_recipe('1', 'Good'));
    final bad = File('${dir.path}/broken.json');
    await bad.writeAsString('{ not json');
    expect((await s.read()).map((r) => r.title), ['Good']);
    expect(await bad.exists(), isTrue);
  });

  test('a leftover temporary file from a crashed save is ignored', () async {
    final s = store();
    await s.save(_recipe('1', 'Good'));
    await File('${dir.path}/2.json.tmp').writeAsString('{"half":');
    expect((await s.read()).map((r) => r.title), ['Good']);
  });

  test('overlapping saves all land', () async {
    final s = store();
    await Future.wait([
      for (var i = 1; i <= 20; i++) s.save(_recipe('$i', 'Recipe $i')),
    ]);
    expect(await s.read(), hasLength(20));
  });

  test('legacy recipes are copied once and the legacy copy is kept', () async {
    final legacy = _FakeLegacyStore([
      _recipe('10', 'Old one'),
      _recipe('11', 'Old two'),
    ]);
    final s = store(legacy: legacy);
    expect((await s.read()).map((r) => r.title), ['Old one', 'Old two']);
    expect(legacy.recipes, hasLength(2));

    // Edit one, then restart: the migration must not overwrite the edit.
    await s.save(_recipe('10', 'Old one, edited'));
    final restarted = store(legacy: legacy);
    final all = await restarted.read();
    expect(all, hasLength(2));
    expect(all.first.title, 'Old one, edited');
  });

  test('a recipe deleted after migration does not come back', () async {
    final legacy = _FakeLegacyStore([_recipe('10', 'Old one')]);
    final s = store(legacy: legacy);
    await s.read();
    await s.delete('10');
    expect(await store(legacy: legacy).read(), isEmpty);
  });

  test('migration reads real shared_preferences data', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final old = LocalRecipeStore();
    await old.save(_recipe('5', 'From prefs'));
    await old.save(_recipe('5', 'From prefs, edited'));
    expect((await old.read()), hasLength(1));
    final s = store(legacy: LocalRecipeStore());
    expect((await s.read()).single.title, 'From prefs, edited');
  });

  test('if the legacy read fails, nothing is lost and it retries', () async {
    final failing = _FailingOnce(_recipe('1', 'Old'));
    final s = store(legacy: failing);
    expect(await s.read(), isEmpty);
    expect((await s.read()).single.title, 'Old');
  });

  test('cover photo path is stored relative to Documents', () async {
    final s = store();
    await s.save(_withPhoto('1', '${docs.path}/recipe_images/9.jpg'));
    final raw = File('${dir.path}/1.json').readAsStringSync();
    expect(raw.contains('"imagePath":"recipe_images/9.jpg"'), isTrue);
    expect(raw.contains(docs.path), isFalse);
    expect(
      (await s.read()).single.imagePath,
      '${docs.path}/recipe_images/9.jpg',
    );
  });

  test('photo still found when the Documents folder has moved', () async {
    final s = store();
    await s.save(_withPhoto('1', '${docs.path}/recipe_images/9.jpg'));
    // Simulate iOS giving the app a new container path.
    final moved = Directory('${docs.path}_moved');
    await docs.rename(moved.path);
    docs = moved;
    final after = FileRecipeStore(
      directory: () async => Directory('${docs.path}/recipes'),
      documentsDirectory: () async => docs,
    );
    expect(
      (await after.read()).single.imagePath,
      '${docs.path}/recipe_images/9.jpg',
    );
  });

  test('old absolute path from a moved container is repaired', () async {
    final legacy = _FakeLegacyStore([
      _withPhoto('7', '/var/mobile/OLD-UUID/Documents/recipe_images/7.jpg'),
    ]);
    final all = await store(legacy: legacy).read();
    expect(all.single.imagePath, '${docs.path}/recipe_images/7.jpg');
    expect(
      legacy.recipes.single.imagePath,
      '/var/mobile/OLD-UUID/Documents/recipe_images/7.jpg',
    );
  });

  test('a photo outside Documents keeps its path', () async {
    final s = store();
    await s.save(_withPhoto('1', '/tmp/somewhere/else.jpg'));
    expect((await s.read()).single.imagePath, '/tmp/somewhere/else.jpg');
  });
}

class _FailingOnce implements RecipeStore {
  _FailingOnce(this.recipe);
  final Recipe recipe;
  var _failed = false;
  @override
  Future<List<Recipe>> read() async {
    if (!_failed) {
      _failed = true;
      throw StateError('legacy store unavailable');
    }
    return [recipe];
  }

  @override
  Future<void> save(Recipe recipe) async {}
  @override
  Future<void> delete(String recipeId) async {}
}
