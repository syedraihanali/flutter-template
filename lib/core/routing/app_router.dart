import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session.dart';
import '../config/app_version.dart';
import '../feature/app_feature.dart';
import '../logging/log.dart';
import '../screens/not_found_screen.dart';
import '../screens/update_required_screen.dart';
import 'app_shell.dart';

/// The navigator above everything. Dialogs and messages without a context use
/// it.
final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(debugLabel: 'root'),
);

/// All pages of the app, collected from the features.
///
/// In a widget navigate with `context.go(path)` (replaces the page) or
/// `context.push(path)` (opens on top). Without a context use
/// `ref.read(routerProvider).go(path)`.
final routerProvider = Provider<GoRouter>((ref) {
  final features = ref.watch(featuresProvider);
  final tabs = [for (final feature in features) ...feature.tabs];
  final start = tabs.isEmpty ? '/' : tabs.first.path;

  // Runs the redirects again when a login, an update or a feature changes.
  final changes = _Changes();
  ref.onDispose(changes.dispose);
  for (final trigger in [
    updateRequiredProvider,
    sessionProvider.select((session) => session.isLoggedIn),
    for (final feature in features) ...feature.redirectTriggers,
  ]) {
    ref.listen(trigger, (_, _) => changes.notify());
  }

  final router = GoRouter(
    navigatorKey: ref.watch(rootNavigatorKeyProvider),
    initialLocation: start,
    refreshListenable: changes,
    redirect: (_, state) {
      final mustUpdate = ref.read(updateRequiredProvider);
      final isUpdatePage = state.uri.path == UpdateRequiredScreen.path;
      if (mustUpdate) return isUpdatePage ? null : UpdateRequiredScreen.path;
      for (final feature in features) {
        final path = feature.redirect(ref, state);
        if (path != null) return path == '${state.uri}' ? null : path;
      }
      return null;
    },
    observers: [_LogObserver()],
    errorBuilder: (_, state) => NotFoundScreen(address: '${state.uri}'),
    routes: [
      // "/" always leads to the start page, whatever its address is.
      if (start != '/') GoRoute(path: '/', redirect: (_, _) => start),
      if (tabs.isNotEmpty) appShellRoute(tabs),
      for (final feature in features) ...feature.routes,
      GoRoute(
        path: UpdateRequiredScreen.path,
        builder: (_, _) => const UpdateRequiredScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Opens an address that came from outside: a push message, a QR code, a link.
/// Unknown or strange ones are ignored, so nobody can crash the app with them.
void openLink(Ref ref, String? link) {
  final uri = Uri.tryParse(link ?? '');
  if (uri == null || !uri.path.startsWith('/')) return;
  Log.i('Opens ${uri.path}', tag: 'router');
  ref
      .read(routerProvider)
      .go(uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path);
}

/// The addresses of all pages that need no value, such as an id. For tests and
/// the showcase.
List<String> pagesOf(GoRouter router) {
  final pages = <String>[];
  void collect(List<RouteBase> routes, String parent) {
    for (final route in routes) {
      var path = parent;
      if (route is GoRoute) {
        path = route.path.startsWith('/')
            ? route.path
            : '$parent/${route.path}';
        final isPage = route.builder != null || route.pageBuilder != null;
        if (isPage && !path.contains(':')) pages.add(path);
      }
      collect(route.routes, path);
    }
  }

  collect(router.configuration.routes, '');
  return pages;
}

class _Changes extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Writes the page the user is on to the log. That helps to understand a crash.
class _LogObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('opened', route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('closed', route);

  void _log(String what, Route<dynamic> route) {
    final name = route.settings.name;
    if (name != null) Log.d('$name $what', tag: 'router');
  }
}
