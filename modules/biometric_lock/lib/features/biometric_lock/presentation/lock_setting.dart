import '../../../core/ui.dart';
import '../controller/lock_controller.dart';

class LockSetting extends ConsumerWidget {
  const LockSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SettingsGroup(
      children: [
        SettingsSwitch(
          icon: Icons.fingerprint_rounded,
          title: l10n.biometricLockTitle,
          text: l10n.biometricLockText,
          value: ref.watch(lockProvider).isOn,
          onChanged: (isOn) => ref
              .read(messengerProvider)
              .attempt(
                () => ref
                    .read(lockProvider.notifier)
                    .setOn(l10n.biometricLockReason, isOn: isOn),
              ),
        ),
      ],
    );
  }
}
