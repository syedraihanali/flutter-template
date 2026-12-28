import 'package:flutter/foundation.dart';

/// Where this build is used.
enum AppEnvironment { dev, staging, prod }

/// Settings that are fixed when the app is built.
///
/// Pass them in a file:
/// `flutter run --dart-define-from-file=config/dev.json`.
/// Without a file every value has its default and the app works without a
/// server.
///
/// Never put a secret here. Anyone can read these values from the finished app.
@immutable
final class AppConfig {
  const AppConfig({
    this.environment = AppEnvironment.dev,
    this.apiUrl = '',
    this.socketUrl = '',
    this.requiresLogin = false,
    this.flags = const {},
  });

  /// Reads `ENV`, `API_URL`, `SOCKET_URL`, `REQUIRES_LOGIN` and `FLAGS`.
  factory AppConfig.fromEnvironment() {
    const environment = String.fromEnvironment(
      'ENV',
      defaultValue: kReleaseMode ? 'prod' : 'dev',
    );
    const apiUrl = String.fromEnvironment('API_URL');
    const flags = String.fromEnvironment('FLAGS');
    return AppConfig(
      environment: AppEnvironment.values.firstWhere(
        (value) => value.name == environment,
        orElse: () => throw ArgumentError(
          'ENV is "$environment". Use dev, staging or prod.',
        ),
      ),
      apiUrl: _withoutLastSlash(apiUrl),
      socketUrl: _withoutLastSlash(const String.fromEnvironment('SOCKET_URL')),
      requiresLogin: const bool.fromEnvironment(
        'REQUIRES_LOGIN',
        defaultValue: apiUrl != '',
      ),
      flags: {
        for (final flag in flags.split(','))
          if (flag.trim().isNotEmpty) flag.trim(),
      },
    );
  }

  final AppEnvironment environment;

  /// Address of the server, such as `https://api.example.com`. Empty means the
  /// app has no server: everything stays on the device and nothing is synced.
  final String apiUrl;

  /// Address for live data, such as `wss://api.example.com/live`.
  final String socketUrl;

  /// Whether the user has to log in before using the app. True by default as
  /// soon as there is a server.
  final bool requiresLogin;

  /// Unfinished or optional parts that are switched on in this build:
  /// `FLAGS=newCheckout,chat`.
  final Set<String> flags;

  bool get hasServer => apiUrl.isNotEmpty;
  bool get isProduction => environment == AppEnvironment.prod;
  bool isOn(String flag) => flags.contains(flag);

  static String _withoutLastSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}

/// Facts about the app that are shown to the user. An empty value hides its
/// entry on the settings page.
@immutable
final class AppInfo {
  const AppInfo({
    required this.name,
    this.supportEmail = '',
    this.privacyUrl = '',
    this.termsUrl = '',
    this.appStoreId = '',
  });

  final String name;
  final String supportEmail;
  final String privacyUrl;
  final String termsUrl;

  /// The number in the App Store link. Needed to open the store page on iOS.
  final String appStoreId;
}
