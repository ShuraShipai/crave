import 'package:flutter/services.dart';

/// Runs on-device text recognition through the native iOS/Android bridge.
class RecipeTextRecognizer {
  static const _channel = MethodChannel('crave/recipe_text');

  Future<String> recognize(String imagePath) async =>
      await _channel.invokeMethod<String>('recognize', {'path': imagePath}) ??
      '';
}
