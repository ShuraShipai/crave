import '../domain/recipe.dart';

/// Turns a [Recipe] into JSON and back. Every store uses this one codec, so a
/// recipe saved by one store can be read by another (important for migration).
abstract final class RecipeJsonCodec {
  /// The format version written today. Older records have no version.
  static const int schemaVersion = 3;

  static Map<String, dynamic> toJson(Recipe recipe) => {
    'schemaVersion': schemaVersion,
    'id': recipe.id,
    'title': recipe.title,
    'ingredients': recipe.ingredients,
    'method': recipe.method,
    'methodTimersMinutes': recipe.methodTimersMinutes,
    'imagePath': recipe.imagePath,
    'sourceImageUrl': recipe.sourceImageUrl,
    'sourcePublisher': recipe.sourcePublisher,
    'sourceUrl': recipe.sourceUrl,
    'category': recipe.category,
    'durationMinutes': recipe.durationMinutes,
    'portions': recipe.portions,
    'yieldUnit': recipe.yieldUnit,
    'isFavourite': recipe.isFavourite,
    'deletedAt': recipe.deletedAt?.toUtc().toIso8601String(),
  };

  static Recipe fromJson(Map<String, dynamic> json) {
    final category = json['category'] as String?;
    final durationMinutes = json['durationMinutes'] as int?;
    final portions = json['portions'] as int?;
    final isLegacyRecord = json['schemaVersion'] == null;
    // Earlier unversioned records silently received these prototype defaults.
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      ingredients: (json['ingredients'] as List<dynamic>).cast<String>(),
      method: (json['method'] as List<dynamic>? ?? const []).cast<String>(),
      methodTimersMinutes:
          (json['methodTimersMinutes'] as List<dynamic>?)
              ?.map((value) => value as int?)
              .toList() ??
          const [],
      imagePath: json['imagePath'] as String?,
      sourceImageUrl: json['sourceImageUrl'] as String?,
      sourcePublisher: json['sourcePublisher'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      category: isLegacyRecord && category == 'Recipe' ? null : category,
      durationMinutes: isLegacyRecord && durationMinutes == 25
          ? null
          : durationMinutes,
      portions: isLegacyRecord && portions == 2 ? null : portions,
      yieldUnit: json['yieldUnit'] as String?,
      isFavourite: json['isFavourite'] as bool? ?? false,
      deletedAt: DateTime.tryParse(json['deletedAt'] as String? ?? ''),
    );
  }
}
