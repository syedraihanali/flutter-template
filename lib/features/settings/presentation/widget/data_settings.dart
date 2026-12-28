import '../../../../core/data.dart' show OutboxEntry;
import '../../../../core/ui.dart';
import '../../controller/settings_controller.dart';

/// The state of the sync and "delete all data".
class DataSettings extends ConsumerWidget {
  const DataSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sync = ref.watch(syncProvider);
    return SettingsGroup(
      title: l10n.settingsData,
      children: [
        if (sync.isEnabled)
          SettingsTile(
            icon: sync.failure == null
                ? Icons.cloud_done_outlined
                : Icons.cloud_off_outlined,
            title: l10n.settingsSync,
            text: _syncText(l10n, sync),
            onTap: sync.isSyncing
                ? null
                : () => ref.read(syncProvider.notifier).sync(),
          ),
        if (sync.refused > 0)
          SettingsTile(
            icon: Icons.warning_amber_rounded,
            title: l10n.settingsRefused(sync.refused),
            text: l10n.settingsRefusedText,
            onTap: () => showAppSheet<void>(
              context,
              title: l10n.settingsRefused(sync.refused),
              builder: (_) => const _RefusedChanges(),
            ),
          ),
        // With a login, "log out" and "delete account" do this.
        if (!ref.watch(sessionProvider).isLoggedIn)
          SettingsTile(
            icon: Icons.delete_forever_outlined,
            title: l10n.settingsDeleteData,
            isDangerous: true,
            onTap: () => _deleteData(ref, l10n),
          ),
      ],
    );
  }

  static String _syncText(AppLocalizations l10n, SyncStatus sync) {
    if (sync.isSyncing) return l10n.settingsSyncing;
    if (sync.waiting > 0) return l10n.settingsSyncWaiting(sync.waiting);
    if (sync.failure case final failure?) return failure.text(l10n);
    final last = sync.lastSyncedAt;
    return last == null
        ? l10n.settingsSyncNever
        : l10n.settingsSyncLast(last.friendlyText(l10n));
  }

  Future<void> _deleteData(WidgetRef ref, AppLocalizations l10n) async {
    final messenger = ref.read(messengerProvider);
    final session = ref.read(sessionProvider.notifier);
    final isSure = await messenger.confirm(
      title: l10n.settingsDeleteDataTitle,
      text: l10n.settingsDeleteDataText,
      confirmLabel: l10n.delete,
      isDangerous: true,
    );
    if (!isSure) return;
    await messenger.attempt(
      () => messenger.whileLoading(session.deleteAllData()),
      success: l10n.settingsDeleteDataDone,
    );
  }
}

/// What the server did not accept, and why.
class _RefusedChanges extends ConsumerWidget {
  const _RefusedChanges();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(refusedChangesProvider).value ?? const [];
    if (entries.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(20.r),
        child: Text(context.l10n.settingsSyncDone, textAlign: TextAlign.center),
      );
    }
    return Column(
      children: [
        for (final entry in entries)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _RefusedChange(entry, key: ValueKey(entry.position)),
          ),
      ],
    );
  }
}

class _RefusedChange extends ConsumerWidget {
  const _RefusedChange(this.entry, {super.key});

  final OutboxEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = ref.read(refusedActionsProvider);
    final name =
        entry.body.getStringOrNull('title') ??
        entry.body.getStringOrNull('name') ??
        entry.collection.capitalized;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppText.label),
          if (entry.error != null) ...[
            const Gap(4),
            Text(
              entry.error!,
              style: AppText.caption.colored(context.colors.danger),
            ),
          ],
          const Gap(8),
          Row(
            children: [
              AppButton(
                label: l10n.tryAgain,
                style: AppButtonStyle.soft,
                isWide: false,
                onPressed: () => actions.tryAgain(entry),
              ),
              const Gap(8),
              AppButton(
                label: l10n.settingsRefusedDrop,
                style: AppButtonStyle.text,
                isDangerous: true,
                isWide: false,
                onPressed: () => actions.giveUp(entry),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
