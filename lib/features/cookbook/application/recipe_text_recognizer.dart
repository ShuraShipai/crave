import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Runs on-device text recognition through the native iOS/Android bridge.
class RecipeTextRecognizer {
  static const _channel = MethodChannel('crave/recipe_text');

  Future<String> recognize(String imagePath) async {
    try {
      return await _channel.invokeMethod<String>('recognize', {
            'path': imagePath,
          }) ??
          '';
    } catch (error, stack) {
      debugPrint('Crave: reading text from $imagePath failed: $error\n$stack');
      rethrow;
    }
  }
}
