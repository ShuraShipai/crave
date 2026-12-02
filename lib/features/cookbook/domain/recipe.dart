class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    this.ingredients = const [],
    this.method = const [],
    this.methodTimersMinutes = const [],
    this.imagePath,
    this.sourceImageUrl,
    this.sourcePublisher,
    this.sourceUrl,
    this.category,
    this.durationMinutes,
    this.portions,
    this.yieldUnit,
    this.isFavourite = false,
    this.deletedAt,
  });

  final String id;
  final String title;
  final List<String> ingredients;
  final List<String> method;
  final List<int?> methodTimersMinutes;
  final String? imagePath;
  final String? sourceImageUrl;
  final String? sourcePublisher;
  final String? sourceUrl;
  final String? category;
  final int? durationMinutes;
  final int? portions;
  final String? yieldUnit;

  /// Marked with a heart by the owner.
  final bool isFavourite;

  /// Set when the recipe is moved to Recently Deleted. Null means it is live.
  final DateTime? deletedAt;

  /// The same recipe with a different cover photo path.
  Recipe withImagePath(String? path) => Recipe(
    id: id,
    title: title,
    ingredients: ingredients,
    method: method,
    methodTimersMinutes: methodTimersMinutes,
    imagePath: path,
    sourceImageUrl: sourceImageUrl,
    sourcePublisher: sourcePublisher,
    sourceUrl: sourceUrl,
    category: category,
    durationMinutes: durationMinutes,
    portions: portions,
    yieldUnit: yieldUnit,
    isFavourite: isFavourite,
    deletedAt: deletedAt,
  );

  /// The same recipe with a different favourite flag.
  Recipe withFavourite(bool value) => _copy(isFavourite: value);

  /// The same recipe moved to Recently Deleted at [when].
  Recipe deletedOn(DateTime when) => _copy(deletedAt: when);

  /// The same recipe, live again.
  Recipe restored() => _copy(clearDeletedAt: true);

  Recipe _copy({
    bool? isFavourite,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) => Recipe(
    id: id,
    title: title,
    ingredients: ingredients,
    method: method,
    methodTimersMinutes: methodTimersMinutes,
    imagePath: imagePath,
    sourceImageUrl: sourceImageUrl,
    sourcePublisher: sourcePublisher,
    sourceUrl: sourceUrl,
    category: category,
    durationMinutes: durationMinutes,
    portions: portions,
    yieldUnit: yieldUnit,
    isFavourite: isFavourite ?? this.isFavourite,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
  );
}
