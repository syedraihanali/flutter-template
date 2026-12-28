import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/developer_screen.dart';
import 'presentation/settings_screen.dart';

/// Look, language, notifications, sync and the facts about the app. The other
/// features add their own parts with `AppFeature.settings`.
final class SettingsFeature extends AppFeature {
  const SettingsFeature();

  @override
  String get name => 'settings';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.settings,
      label: (l10n) => l10n.settingsTab,
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      builder: (_, _) => const SettingsScreen(),
    ),
  ];

  @override
  List<RouteBase> get routes => [
    appRoute(Routes.developer, (_) => const DeveloperScreen()),
  ];

  /// Users of the finished app cannot open the page for developers.
  @override
  String? redirect(Ref ref, GoRouterState state) =>
      state.uri.path == Routes.developer &&
          ref.read(appSetupProvider).config.isProduction
      ? '/'
      : null;
}
