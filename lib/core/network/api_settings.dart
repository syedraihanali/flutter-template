import 'package:flutter/foundation.dart';

import 'json.dart';

/// How the server of this project works. Set it in `lib/app/api_settings.dart`.
@immutable
final class ApiSettings {
  const ApiSettings({
    this.refreshPath = '/auth/refresh',
    this.refreshBody = _refreshBody,
    this.headers = const {},
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(minutes: 2),
    this.maxRetries = 2,
    this.syncNeedsLogin = true,
  });

  /// Exchanges the refresh token for a new access token. Only used when the
  /// login answer contained a refresh token.
  final String refreshPath;

  /// The body of the refresh request.
  final Json Function(String refreshToken) refreshBody;

  /// Sent with every request, such as an API version.
  final Map<String, String> headers;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Long, because it includes uploads.
  final Duration sendTimeout;

  /// How often a request is repeated by itself when the server is busy or the
  /// connection broke. Requests that create something are only repeated when
  /// they have an idempotency key.
  final int maxRetries;

  /// Whether changes are only uploaded for a user who is logged in. They wait on
  /// the device until then.
  final bool syncNeedsLogin;

  static Json _refreshBody(String refreshToken) => {
    'refresh_token': refreshToken,
  };
}
