/// The addresses of all pages.
///
/// They are in one place, because features may open each other's pages but do
/// not know each other. A page with a value in its address gets a function.
abstract final class Routes {
  static const String home = '/home';
}
