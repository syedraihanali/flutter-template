import '../../../../core/ui.dart';
import '../../controller/settings_controller.dart';

/// Light and dark mode, color, language and notifications.
class LookSettings extends ConsumerWidget {
  const LookSettings({super.key});

  static String _modeText(AppLocalizations l10n, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.system => l10n.settingsThemeSystem,
        ThemeMode.light => l10n.settingsThemeLight,
        ThemeMode.dark => l10n.settingsThemeDark,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ref.watch(themeProvider);
    final brands = ref.read(themeProvider.notifier).brands;
    final locale = ref.watch(localeProvider);
    final isAllowed = ref.watch(notificationsAllowedProvider).value;
    return SettingsGroup(
      title: l10n.settingsLook,
      children: [
        SettingsTile(
          icon: context.isDark
              ? Icons.dark_mode_outlined
              : Icons.light_mode_outlined,
          title: l10n.settingsTheme,
          value: _modeText(l10n, theme.mode),
          onTap: () => _pickMode(context, ref),
        ),
        // An entry with only one choice would be useless.
        if (brands.length > 1)
          SettingsTile(
            icon: Icons.palette_outlined,
            title: l10n.settingsColor,
            value: theme.brand.name,
            onTap: () => _pickBrand(context, ref),
          ),
        if (AppLocalizations.supportedLocales.length > 1)
          SettingsTile(
            icon: Icons.translate_rounded,
            title: l10n.settingsLanguage,
            value: locale == null
                ? l10n.settingsLanguageSystem
                : languageName(locale),
            onTap: () => _pickLanguage(context, ref),
          ),
        if (isAllowed != null)
          SettingsTile(
            icon: Icons.notifications_none_rounded,
            title: l10n.settingsNotifications,
            value: isAllowed ? l10n.settingsOn : l10n.settingsOff,
            onTap: () => _changeNotifications(ref, isAllowed: isAllowed),
          ),
      ],
    );
  }

  Future<void> _pickMode(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = ref.read(themeProvider.notifier);
    final mode = await showOptions(
      context,
      title: l10n.settingsTheme,
      selected: ref.read(themeProvider).mode,
      options: [
        for (final (mode, icon) in const [
          (ThemeMode.system, Icons.smartphone_rounded),
          (ThemeMode.light, Icons.light_mode_outlined),
          (ThemeMode.dark, Icons.dark_mode_outlined),
        ])
          SheetOption(mode, _modeText(l10n, mode), icon: icon),
      ],
    );
    if (mode != null) await controller.setMode(mode);
  }

  Future<void> _pickBrand(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(themeProvider.notifier);
    final brand = await showOptions(
      context,
      title: context.l10n.settingsColor,
      selected: ref.read(themeProvider).brand,
      options: [
        for (final brand in controller.brands) SheetOption(brand, brand.name),
      ],
    );
    if (brand != null) await controller.setBrand(brand);
  }

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = ref.read(localeProvider.notifier);
    // An empty text stands for the language of the phone. Null means that the
    // sheet was closed.
    final tag = await showOptions(
      context,
      title: l10n.settingsLanguage,
      selected: ref.read(localeProvider)?.toLanguageTag() ?? '',
      options: [
        SheetOption('', l10n.settingsLanguageSystem),
        for (final locale in AppLocalizations.supportedLocales)
          SheetOption(locale.toLanguageTag(), languageName(locale)),
      ],
    );
    if (tag == null) return;
    await controller.setLocale(
      AppLocalizations.supportedLocales.firstWhereOrNull(
        (locale) => locale.toLanguageTag() == tag,
      ),
    );
  }

  /// The system asks only once. After that only its own settings can change it.
  Future<void> _changeNotifications(
    WidgetRef ref, {
    required bool isAllowed,
  }) async {
    final notifications = ref.read(notificationsProvider);
    final isNowAllowed = !isAllowed && await notifications.askPermission();
    if (!isNowAllowed) await notifications.openSettings();
    if (ref.context.mounted) ref.invalidate(notificationsAllowedProvider);
  }
}
