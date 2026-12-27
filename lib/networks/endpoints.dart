/// Server address. Change the default for every new project.
///
/// Another server for one run or build:
/// `flutter run --dart-define=API_URL=https://staging.example.com`
const String url = String.fromEnvironment(
  "API_URL",
  defaultValue: "https://api.example.com",
);

final class Endpoints {
  Endpoints._();

  /// Exchanges the refresh token for a new access token. Only called when the
  /// login response contained a refresh token. See dio/auth_interceptor.dart.
  static String refreshToken() => "/auth/refresh";

  static String examples() => "/examples";
}
