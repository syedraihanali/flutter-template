import 'package:flutter/services.dart';

import '../../../core/ui.dart';

/// What a developer or tester wants to know: how this build is set up, and the
/// last lines of the log. Hold the version on the settings page to open it. It
/// does not exist in production, so its texts are not translated.
class DeveloperScreen extends ConsumerStatefulWidget {
  const DeveloperScreen({super.key});

  @override
  ConsumerState<DeveloperScreen> createState() => _DeveloperScreenState();
}

class _DeveloperScreenState extends ConsumerState<DeveloperScreen> {
  bool _onlyProblems = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: Log.history.join('\n')));
    ref.read(messengerProvider).success('The log was copied');
  }

  Future<void> _testNotification() async {
    final notifications = ref.read(notificationsProvider);
    if (!await notifications.askPermission()) {
      throw const Failure(FailureType.permission);
    }
    await notifications.show(
      const AppNotification(
        id: 'test',
        title: 'It works',
        text: 'Tap to open the start page.',
        link: '/',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(appSetupProvider);
    final config = setup.config;
    final session = ref.watch(sessionProvider);
    final entries = [
      for (final entry in Log.history.reversed)
        if (!_onlyProblems || entry.level.index >= LogLevel.warning.index)
          entry,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer'),
        actions: [
          IconButton(
            tooltip: 'Copy the log',
            icon: const Icon(Icons.copy_rounded),
            onPressed: _copy,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          SettingsGroup(
            title: 'This build',
            children: [
              for (final (title, value) in [
                ('Environment', config.environment.name),
                ('Server', config.apiUrl.orNull ?? 'none'),
                ('Live data', config.socketUrl.orNull ?? 'none'),
                ('Login', session.isLoggedIn ? 'yes' : 'no'),
                ('Flags', config.flags.join(', ').orNull ?? 'none'),
                ('Features', setup.features.map((f) => f.name).join(', ')),
              ])
                ListTile(title: Text(title), subtitle: Text(value)),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Notification',
                  style: AppButtonStyle.soft,
                  onPressed: _testNotification,
                ),
              ),
              const Gap(10),
              Expanded(
                child: AppButton(
                  label: 'Sync from start',
                  style: AppButtonStyle.soft,
                  onPressed: ref.watch(syncProvider).isEnabled
                      ? () => ref.read(syncProvider.notifier).syncFromStart()
                      : null,
                ),
              ),
            ],
          ),
          const Gap(20),
          Row(
            children: [
              Expanded(child: Text('Log', style: AppText.subtitle)),
              FilterChip(
                label: const Text('Problems'),
                selected: _onlyProblems,
                onSelected: (value) => setState(() => _onlyProblems = value),
              ),
            ],
          ),
          const Gap(8),
          for (final entry in entries.take(150))
            Padding(
              padding: EdgeInsets.symmetric(vertical: 3.h),
              child: Text(
                '$entry',
                style: AppText.size(11).colored(switch (entry.level) {
                  LogLevel.error => context.colors.danger,
                  LogLevel.warning => context.colors.warning,
                  LogLevel.info => context.colors.text,
                  LogLevel.debug => context.colors.textMuted,
                }),
              ),
            ),
        ],
      ),
    );
  }
}
