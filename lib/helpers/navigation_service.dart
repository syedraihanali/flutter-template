import 'package:material_ui/material_ui.dart';

/// Navigation without a BuildContext. [arguments] arrive in the `case` of
/// all_routes.dart as `settings.arguments`.
final class NavigationService {
  NavigationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static BuildContext? get context => navigatorKey.currentContext;
  static NavigatorState get _navigator => navigatorKey.currentState!;

  /// Opens a screen on top.
  static Future<dynamic> navigateTo(String routeName, [Object? arguments]) =>
      _navigator.pushNamed(routeName, arguments: arguments);

  /// Opens a screen in place of the current one.
  static Future<dynamic> navigateToReplacement(String routeName,
          [Object? arguments]) =>
      _navigator.pushReplacementNamed(routeName, arguments: arguments);

  /// Opens a screen and closes all others. After login use it with
  /// `Routes.firstScreen`.
  static Future<dynamic> navigateToUntilReplacement(String routeName,
          [Object? arguments]) =>
      _navigator.pushNamedAndRemoveUntil(routeName, (route) => false,
          arguments: arguments);

  static bool get canGoBack => navigatorKey.currentState?.canPop() ?? false;

  /// Closes the current screen or dialog and hands [result] to the one that
  /// opened it. Does nothing on the last screen.
  static void goBack([Object? result]) {
    if (canGoBack) _navigator.pop(result);
  }
}
