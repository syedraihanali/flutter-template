import '../../core/ui.dart';
import 'presentation/lock_layer.dart';
import 'presentation/lock_setting.dart';

/// Hides the app until the owner of the phone unlocks it. It protects against
/// curious people, not against somebody who can open the phone.
final class BiometricLockFeature extends AppFeature {
  const BiometricLockFeature();

  @override
  String get name => 'biometric_lock';

  @override
  List<Widget> get settings => const [LockSetting()];

  @override
  Widget wrapApp(Widget child) => LockLayer(child: child);
}
