import '../../../../app/routes.dart';
import '../../../../core/ui.dart';
import '../../data/auth_repository.dart';

/// Login, logout and "delete account" on the settings page. An app without a
/// server has none of them.
class AccountSettings extends ConsumerWidget {
  const AccountSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!ref.watch(appSetupProvider).config.hasServer) {
      return const SizedBox.shrink();
    }
    final isLoggedIn = ref.watch(sessionProvider).isLoggedIn;
    return SettingsGroup(
      title: l10n.authAccount,
      children: [
        if (!isLoggedIn)
          SettingsTile(
            icon: Icons.login_rounded,
            title: l10n.authLoginRow,
            text: l10n.authLoginRowText,
            onTap: () =>
                context.push('${Routes.login}?from=${Routes.settings}'),
          )
        else ...[
          SettingsTile(
            icon: Icons.logout_rounded,
            title: l10n.authLogout,
            onTap: () => _logout(ref, l10n),
          ),
          SettingsTile(
            icon: Icons.person_remove_outlined,
            title: l10n.authDelete,
            isDangerous: true,
            onTap: () => _delete(ref, l10n),
          ),
        ],
      ],
    );
  }

  Future<void> _logout(WidgetRef ref, AppLocalizations l10n) async {
    final messenger = ref.read(messengerProvider);
    final session = ref.read(sessionProvider.notifier);
    // A last try, so as little as possible is lost.
    final sync = ref.read(syncProvider.notifier);
    if (ref.read(syncProvider).hasUnsentChanges) {
      await messenger.whileLoading(sync.sync());
      if (!ref.context.mounted) return;
    }
    final status = ref.read(syncProvider);
    final unsent = status.waiting + status.refused;
    final isSure = await messenger.confirm(
      title: l10n.authLogoutTitle,
      text: unsent == 0 ? l10n.authLogoutText : l10n.authLogoutUnsent(unsent),
      confirmLabel: l10n.authLogout,
      isDangerous: unsent > 0,
    );
    if (isSure) await messenger.whileLoading(session.logout());
  }

  Future<void> _delete(WidgetRef ref, AppLocalizations l10n) async {
    final messenger = ref.read(messengerProvider);
    final session = ref.read(sessionProvider.notifier);
    final repository = ref.read(authRepositoryProvider);
    final isSure = await messenger.confirm(
      title: l10n.authDeleteTitle,
      text: l10n.authDeleteText,
      confirmLabel: l10n.authDelete,
      isDangerous: true,
    );
    if (!isSure) return;
    await messenger.attempt(
      () => messenger.whileLoading(
        repository.deleteAccount().then((_) => session.logout()),
      ),
    );
  }
}
