import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/forgot_password_screen.dart';
import 'presentation/login_screen.dart';
import 'presentation/register_screen.dart';
import 'presentation/widget/account_settings.dart';

/// Login, registration and "forgot password".
///
/// Without a server nothing of it is visible. With `REQUIRES_LOGIN=false` the
/// app can be used without an account, and the login is a row on the settings
/// page.
final class AuthFeature extends AppFeature {
  const AuthFeature();

  static const Set<String> _pages = {
    Routes.login,
    Routes.register,
    Routes.forgotPassword,
  };

  @override
  String get name => 'auth';

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.login,
      (_) => const LoginScreen(),
      transition: AppTransition.fade,
    ),
    appRoute(Routes.register, (_) => const RegisterScreen()),
    appRoute(Routes.forgotPassword, (_) => const ForgotPasswordScreen()),
  ];

  /// Nobody sees a page before the login, and nobody sees the login after it.
  /// The page the user wanted is remembered in `from`.
  @override
  String? redirect(Ref ref, GoRouterState state) {
    final isLoggedIn = ref.read(sessionProvider).isLoggedIn;
    final isAuthPage = _pages.contains(state.uri.path);
    if (isLoggedIn) {
      if (!isAuthPage) return null;
      final from = state.uri.queryParameters['from'] ?? '/';
      // Only pages of this app, never an address from outside.
      return from.startsWith('/') && !from.startsWith('//') ? from : '/';
    }
    if (isAuthPage || !ref.read(appSetupProvider).config.requiresLogin) {
      return null;
    }
    return Uri(
      path: Routes.login,
      queryParameters: {'from': '${state.uri}'},
    ).toString();
  }

  @override
  List<Widget> get settings => const [AccountSettings()];
}
