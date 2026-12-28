import '../../../core/core.dart';

/// Whether the user has seen the first pages. It stays true after a logout,
/// because it belongs to the device and not to the user.
final onboardingDoneProvider = NotifierProvider<OnboardingController, bool>(
  OnboardingController.new,
);

class OnboardingController extends Notifier<bool> {
  static const Pref<bool> done = Pref('onboarding_done', false);

  @override
  bool build() => ref.watch(keyValueStoreProvider).read(done);

  Future<void> finish() => _set(isDone: true);

  /// Shows the pages again, for testing.
  Future<void> showAgain() => _set(isDone: false);

  Future<void> _set({required bool isDone}) async {
    await ref.read(keyValueStoreProvider).write(done, isDone);
    state = isDone;
  }
}
