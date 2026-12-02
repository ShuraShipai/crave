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
  );
}
