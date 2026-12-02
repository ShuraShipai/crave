import 'package:crave/features/cookbook/application/recipe_text_recognizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('crave/recipe_text');

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  void answer(Future<Object?> Function(MethodCall) handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, handler);

  test('returns the text the phone read, sending the image path', () async {
    MethodCall? seen;
    answer((call) async {
      seen = call;
      return 'Classic Pancakes';
    });
    expect(
      await RecipeTextRecognizer().recognize('/tmp/a.jpg'),
      'Classic Pancakes',
    );
    expect(seen?.method, 'recognize');
    expect(seen?.arguments, {'path': '/tmp/a.jpg'});
  });

  test('a native failure is passed on, not hidden', () async {
    answer(
      (_) async =>
          throw PlatformException(code: 'RECIPE_TEXT_RECOGNITION_FAILED'),
    );
    expect(
      RecipeTextRecognizer().recognize('/tmp/a.jpg'),
      throwsA(isA<PlatformException>()),
    );
  });
}
