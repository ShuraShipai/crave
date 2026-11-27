import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OnboardingCompletionStore {
  Future<bool> read();

  Future<void> write(bool isComplete);
}

class SharedPreferencesOnboardingCompletionStore
    implements OnboardingCompletionStore {
  static const _key = 'crave.onboarding_complete';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<bool> read() async => await _preferences.getBool(_key) ?? false;

  @override
  Future<void> write(bool isComplete) => _preferences.setBool(_key, isComplete);
}

final onboardingCompletionStoreProvider = Provider<OnboardingCompletionStore>(
  (ref) => SharedPreferencesOnboardingCompletionStore(),
);

final onboardingCompleteProvider =
    NotifierProvider<OnboardingCompleteNotifier, bool>(
      OnboardingCompleteNotifier.new,
    );

class OnboardingCompleteNotifier extends Notifier<bool> {
  bool _hasLoaded = false;

  @override
  bool build() => false;

  Future<bool> load() async {
    if (!_hasLoaded) {
      state = await ref.read(onboardingCompletionStoreProvider).read();
      _hasLoaded = true;
    }
    return state;
  }

  Future<void> markComplete() async {
    await ref.read(onboardingCompletionStoreProvider).write(true);
    _hasLoaded = true;
    state = true;
  }
}
