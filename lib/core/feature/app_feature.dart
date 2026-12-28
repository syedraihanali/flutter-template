import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderListenable;
import 'package:go_router/go_router.dart';

import '../../gen/l10n/app_localizations.dart';
import '../app_setup.dart';
import '../sync/sync_handler.dart';

/// One part of the product: tasks, chat, shop, settings.
///
/// A feature is a folder in `lib/features/`. This class is the only thing the
/// rest of the app knows about it. List it in `lib/app/features.dart` to switch
/// it on, remove the line to switch it off.
///
/// Every member has a default, so override only what the feature needs.
abstract class AppFeature {
  const AppFeature();

  /// A short name for the log.
  String get name;

  /// Entries in the main navigation, in the order of the features.
  List<AppTab> get tabs => const [];

  /// Pages that cover the whole screen.
  List<RouteBase> get routes => const [];

  /// Sends the user somewhere else before a page opens, or returns null.
  ///
  /// It runs on every navigation, so it has to be fast. The first feature that
  /// returns a path wins. Returning the address of [state] means "stay here",
  /// and the features after this one are not asked.
  String? redirect(Ref ref, GoRouterState state) => null;

  /// When one of these changes, [redirect] runs again for the current page.
  List<ProviderListenable<Object?>> get redirectTriggers => const [];

  /// Connects the tables of this feature with the server.
  List<SyncHandler> syncHandlers(Ref ref) => const [];

  /// Other ways to log in, shown below the login form, such as "Continue with
  /// Google".
  List<Widget> get loginOptions => const [];

  /// Cards for the start page, such as what is due today.
  List<Widget> get homeCards => const [];

  /// Parts of the settings page, usually one `SettingsGroup`.
  List<Widget> get settings => const [];

  /// Puts something above or below every page, such as a call banner.
  Widget wrapApp(Widget child) => child;

  /// Work that has to be done before the first page, such as starting Firebase.
  List<StartupStep> get startupSteps => const [];

  /// Replaces parts of the core, such as where notifications come from.
  List<Override> get overrides => const [];

  /// Runs once after the first page is visible. For listeners and preparing.
  Future<void> onStart(Ref ref) async {}

  /// Runs after a login.
  Future<void> onLogin(Ref ref) async {}

  /// Runs at logout, before the database is emptied. Remove what is not in the
  /// database: scheduled notifications, files, a push token.
  Future<void> onLogout(Ref ref) async {}
}

/// Something that has to happen before the first page.
///
/// The user looks at the splash screen until it is done, so keep it short and
/// never wait for the server. Work that can wait belongs into
/// [AppFeature.onStart].
final class StartupStep {
  const StartupStep(
    this.name,
    this.run, {
    this.isRequired = false,
    this.timeout = const Duration(seconds: 8),
  });

  final String name;
  final Future<void> Function() run;

  /// Whether the app makes no sense without it. A failed step that is not
  /// required is only reported, and the app starts anyway.
  final bool isRequired;
  final Duration timeout;
}

/// An entry in the main navigation. The app shows a bar at the bottom on a
/// phone and a rail at the side on a tablet. With only one tab it shows none.
@immutable
final class AppTab {
  const AppTab({
    required this.path,
    required this.label,
    required this.icon,
    required this.builder,
    this.selectedIcon,
    this.routes = const [],
    this.badge,
  });

  final String path;
  final String Function(AppLocalizations l10n) label;
  final IconData icon;
  final IconData? selectedIcon;
  final GoRouterWidgetBuilder builder;

  /// Pages that open inside the tab, so the navigation stays visible.
  final List<RouteBase> routes;

  /// A number on the icon, such as unread messages. 0 shows nothing.
  final ProviderListenable<int>? badge;
}

/// The features of the app, from `lib/app/features.dart`.
final featuresProvider = Provider<List<AppFeature>>(
  (ref) => ref.watch(appSetupProvider).features,
);
