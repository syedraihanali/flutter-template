import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:local_auth/local_auth.dart';

import '../../../core/core.dart';

/// Asks the phone who is there. Replace it in tests.
final ownerCheckProvider = Provider<OwnerCheck>(
  (ref) => const DeviceOwnerCheck(),
);

abstract interface class OwnerCheck {
  /// False when the phone has no code, no finger and no face.
  Future<bool> isPossible();
  Future<bool> ask(String reason);
}

final class DeviceOwnerCheck implements OwnerCheck {
  const DeviceOwnerCheck();

  static final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> isPossible() => _auth.isDeviceSupported();

  @override
  Future<bool> ask(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        // The question itself sends the app to the background on some phones.
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (error) {
      Log.w('Not unlocked', tag: 'lock', error: error.code);
      return false;
    }
  }
}

@immutable
final class LockState {
  const LockState({required this.isOn, required this.isLocked});

  /// The choice of the user in the settings.
  final bool isOn;
  final bool isLocked;
}

final lockProvider = NotifierProvider<LockController, LockState>(
  LockController.new,
);

class LockController extends Notifier<LockState> {
  static const Pref<bool> _isOn = Pref('app_lock', false);

  /// A short look at another app does not lock.
  static const Duration grace = Duration(seconds: 30);

  DateTime? _leftAt;
  bool _isAsking = false;

  @override
  LockState build() {
    ref.listen(appLifecycleProvider, (_, lifecycle) {
      if (lifecycle == AppLifecycleState.paused && !_isAsking) {
        _leftAt = clock.now();
      }
      if (lifecycle == AppLifecycleState.resumed) _comeBack();
    });
    final isOn = ref.watch(keyValueStoreProvider).read(_isOn);
    return LockState(isOn: isOn, isLocked: isOn);
  }

  void _comeBack() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (!state.isOn || leftAt == null) return;
    if (clock.now().difference(leftAt) >= grace) {
      state = const LockState(isOn: true, isLocked: true);
    }
  }

  Future<void> unlock(String reason) async {
    if (_isAsking) return;
    if (await _ask(reason) && ref.mounted) {
      state = LockState(isOn: state.isOn, isLocked: false);
    }
  }

  /// Both directions need the owner. So nobody else can switch it off.
  Future<void> setOn(String reason, {required bool isOn}) async {
    if (!await ref.read(ownerCheckProvider).isPossible()) {
      throw const Failure(FailureType.permission, cause: 'no code on phone');
    }
    if (!await _ask(reason) || !ref.mounted) return;
    await ref.read(keyValueStoreProvider).write(_isOn, isOn);
    state = LockState(isOn: isOn, isLocked: false);
  }

  Future<bool> _ask(String reason) async {
    _isAsking = true;
    try {
      return await ref.read(ownerCheckProvider).ask(reason);
    } finally {
      _isAsking = false;
    }
  }
}
