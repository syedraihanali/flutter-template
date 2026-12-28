import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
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
  /// returns a path wins.
  String? redirect(Ref ref, GoRouterState state) => null;

  /// When one of these changes, [redirect] runs again for the current page.
  List<ProviderListenable<Object?>> get redirectTriggers => const [];

  /// Connects the tables of this feature with the server.
  List<SyncHandler> syncHandlers(Ref ref) => const [];

  /// Rows for the settings page.
  List<Widget> get settings => const [];

  /// Puts something above or below every page, such as a call banner.
  Widget wrapApp(Widget child) => child;

  /// Runs once after the first page is visible. For listeners and preparing.
  Future<void> onStart(Ref ref) async {}

  /// Runs after a login.
  Future<void> onLogin(Ref ref) async {}

  /// Runs at logout, before the database is emptied. Remove what is not in the
  /// database: scheduled notifications, files, a push token.
  Future<void> onLogout(Ref ref) async {}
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
