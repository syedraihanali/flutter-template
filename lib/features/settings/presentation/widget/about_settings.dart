import '../../../../app/routes.dart';
import '../../../../core/ui.dart';

/// Help, the legal texts and the version. Entries without an address in
/// `lib/app/app_info.dart` are hidden.
class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final setup = ref.watch(appSetupProvider);
    final version = ref.watch(appVersionProvider);
    final messenger = ref.read(messengerProvider);
    final info = setup.info;
    return SettingsGroup(
      title: l10n.settingsAbout,
      children: [
        if (info.supportEmail.isNotEmpty)
          SettingsTile(
            icon: Icons.help_outline_rounded,
            title: l10n.settingsHelp,
            onTap: () => messenger.attempt(
              () => Links.email(
                info.supportEmail,
                subject: '${info.name} $version',
              ),
            ),
          ),
        if (info.privacyUrl.isNotEmpty)
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.settingsPrivacy,
            onTap: () => messenger.attempt(
              () => Links.open(info.privacyUrl, isInsideApp: true),
            ),
          ),
        if (info.termsUrl.isNotEmpty)
          SettingsTile(
            icon: Icons.gavel_rounded,
            title: l10n.settingsTerms,
            onTap: () => messenger.attempt(
              () => Links.open(info.termsUrl, isInsideApp: true),
            ),
          ),
        SettingsTile(
          icon: Icons.article_outlined,
          title: l10n.settingsLicenses,
          onTap: () => showLicensePage(
            context: context,
            applicationName: info.name,
            applicationVersion: version.name,
          ),
        ),
        SettingsTile(
          icon: Icons.info_outline_rounded,
          title: l10n.settingsVersion,
          value: '$version',
          // Hold it to open the page for developers.
          onLongPress: setup.config.isProduction
              ? null
              : () => context.push(Routes.developer),
        ),
      ],
    );
  }
}
