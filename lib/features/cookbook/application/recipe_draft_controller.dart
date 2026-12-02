import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/widgets/recipe_data.dart';

final recipeDraftProvider =
    NotifierProvider<RecipeDraftController, RecipeDraft>(
      RecipeDraftController.new,
    );

class RecipeDraftController extends Notifier<RecipeDraft> {
  @override
  RecipeDraft build() => const RecipeDraft();

  void start([RecipeDraft draft = const RecipeDraft()]) => state = draft;

  void update(RecipeDraft draft) => state = draft;
}
