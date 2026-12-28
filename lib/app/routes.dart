/// The addresses of all pages.
///
/// They are in one place, because features may open each other's pages but do
/// not know each other. A page with a value in its address gets a function.
abstract final class Routes {
  static const String home = '/home';
  static const String welcome = '/welcome';

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const String tasks = '/tasks';
  static const String newTask = '/task/new';
  static String task(String id) => '/task/$id';

  static const String progress = '/progress';
  static const String settings = '/settings';
  static const String developer = '/developer';
  static const String showcase = '/showcase';
}
