import 'package:flutter/widgets.dart';

import '../../../app/router/route_names.dart';

/// Opens the one recipe editor (the five-step wizard).
///
/// Call this after the recipe draft has been started (see
/// RecipeDraftController). Every way of adding a recipe uses it, so they all
/// land in the same place.
Future<T?> openRecipeEditor<T extends Object?>(BuildContext context) =>
    Navigator.of(context).pushNamed<T>(AppRouteNames.newRecipe);
