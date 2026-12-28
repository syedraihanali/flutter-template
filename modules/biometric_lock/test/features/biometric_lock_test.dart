import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/biometric_lock/biometric_lock_feature.dart';
import 'package:template_flutter/features/biometric_lock/controller/lock_controller.dart';

import '../helpers/pump.dart';
import '../helpers/test_app.dart';

final class _Owner implements OwnerCheck {
  bool isThere = false;
  int asked = 0;

  @override
  Future<bool> isPossible() async => true;

  @override
  Future<bool> ask(String reason) async {
    asked++;
    return isThere;
  }
}

void main() {
  testWidgets('only the owner sees the app', (tester) async {
    tester.useScreen(phone);
    final owner = _Owner();
    final app = TestApp(
      features: const [BiometricLockFeature()],
      overrides: [ownerCheckProvider.overrideWithValue(owner)],
      store: MemoryKeyValueStore()..values['app_lock'] = true,
    );
    await app.open(tester);
    await tester.wait();
    expect(find.text('The app is locked'), findsOneWidget);
    expect(owner.asked, 1);

    owner.isThere = true;
    await tester.tap(find.text('Unlock'));
    await tester.wait();
    expect(find.text('The app is locked'), findsNothing);
    await tester.closeApp();
  });

  test('switching it off needs the owner, too', () async {
    final owner = _Owner();
    final app = TestApp(
      overrides: [ownerCheckProvider.overrideWithValue(owner)],
      store: MemoryKeyValueStore()..values['app_lock'] = true,
    );
    final lock = app.container.read(lockProvider.notifier);
    await lock.setOn('Reason', isOn: false);
    expect(app.container.read(lockProvider).isOn, isTrue);
    owner.isThere = true;
    await lock.setOn('Reason', isOn: false);
    expect(app.container.read(lockProvider).isOn, isFalse);
  });
}
