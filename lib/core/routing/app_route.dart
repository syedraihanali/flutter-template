import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../animations/motion.dart';

/// How a page comes in.
enum AppTransition {
  /// The normal one of the phone, with "swipe back" on iOS and the predictive
  /// back gesture on Android. Right for almost every page.
  platform,

  /// Slides up from the bottom. For something the user finishes or closes, such
  /// as writing a post.
  slideUp,

  /// Fades. For pages that are not deeper or higher, such as login to home.
  fade,

  /// Grows a little while it fades. For a photo or a detail that opens from a
  /// card.
  zoom,

  /// No animation.
  none,
}

/// A page of a feature:
///
/// ```dart
/// appRoute('/notes/:id', (state) => NoteScreen(id: state.pathParameters['id']!))
/// ```
GoRoute appRoute(
  String path,
  Widget Function(GoRouterState state) screen, {
  AppTransition transition = AppTransition.platform,
  List<RouteBase> routes = const [],
}) {
  if (transition == AppTransition.platform) {
    return GoRoute(
      path: path,
      builder: (_, state) => screen(state),
      routes: routes,
    );
  }
  return GoRoute(
    path: path,
    routes: routes,
    pageBuilder: (_, state) => CustomTransitionPage(
      key: state.pageKey,
      name: state.name ?? state.path,
      child: screen(state),
      fullscreenDialog: transition == AppTransition.slideUp,
      transitionDuration: transition == AppTransition.none
          ? Duration.zero
          : Motion.medium,
      reverseTransitionDuration: transition == AppTransition.none
          ? Duration.zero
          : Motion.fast,
      transitionsBuilder: (context, animation, _, child) =>
          _build(transition, context, animation, child),
    ),
  );
}

Widget _build(
  AppTransition transition,
  BuildContext context,
  Animation<double> animation,
  Widget child,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: Motion.enter,
    reverseCurve: Motion.exit,
  );
  final fade = FadeTransition(opacity: curved, child: child);
  if (MediaQuery.disableAnimationsOf(context)) return fade;
  return switch (transition) {
    AppTransition.platform || AppTransition.none => child,
    AppTransition.fade => fade,
    AppTransition.slideUp => SlideTransition(
      position: curved.drive(
        Tween(begin: const Offset(0, 1), end: Offset.zero),
      ),
      child: child,
    ),
    AppTransition.zoom => ScaleTransition(
      scale: curved.drive(Tween(begin: 0.94, end: 1)),
      child: fade,
    ),
  };
}
