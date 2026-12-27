import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import '../common_widgets/unknown_route_screen.dart';
import '../features/example/presentation/example.dart';

final class Routes {
  Routes._();

  /// loading_screen.dart, which picks the first screen. `MyApp.home` opens it.
  static const String firstScreen = '/';
  static const String exampleScreen = '/ExampleScreen';
}

final class RouteGenerator {
  RouteGenerator._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.exampleScreen:
        return _screen(const ExampleScreen(), settings);

      default:
        return null; // MyApp then uses unknownRoute
    }
  }

  /// A route name without a `case` above.
  static Route<dynamic> unknownRoute(RouteSettings settings) =>
      _screen(const UnknownRouteScreen(), settings);

  /// Swipe back on iOS, a short fade on Android.
  static Route<dynamic> _screen(Widget screen, RouteSettings settings) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return CupertinoPageRoute(settings: settings, builder: (_) => screen);
    }
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => screen,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.ease)),
        child: child,
      ),
    );
  }
}
