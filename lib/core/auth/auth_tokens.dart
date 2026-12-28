import 'dart:convert';

import 'package:flutter/foundation.dart';

/// What the server gives the app after a login.
@immutable
final class AuthTokens {
  const AuthTokens({required this.accessToken, this.refreshToken, this.userId});

  /// Proves the login. Every request sends it.
  final String accessToken;

  /// Gets a new [accessToken] when it expires. Null when the server has none.
  final String? refreshToken;

  /// Who is logged in. It decides whether the data on the device may stay when
  /// somebody logs in again after an expired login.
  final String? userId;

  /// Finds the tokens in the answer to a login or refresh request.
  ///
  /// Looks for `access_token`, `accessToken` or `token`, and for
  /// `refresh_token` or `refreshToken`, at the top or inside `data` or
  /// `tokens`. The user id comes from `user.id` and similar places, or from the
  /// token itself when it is a JWT. Null when there is no access token.
  static AuthTokens? find(Object? response) {
    final access = _find(response, const [
      'access_token',
      'accessToken',
      'token',
    ]);
    if (access == null) return null;
    return AuthTokens(
      accessToken: access,
      refreshToken: _find(response, const ['refresh_token', 'refreshToken']),
      userId: _findUserId(response) ?? _userIdInJwt(access),
    );
  }

  static String? _find(Object? map, List<String> names) {
    if (map is! Map) return null;
    for (final name in names) {
      final value = map[name];
      if (value is String && value.isNotEmpty) return value;
    }
    return _find(map['tokens'], names) ?? _find(map['data'], names);
  }

  static String? _findUserId(Object? map) {
    if (map is! Map) return null;
    final user = map['user'];
    final value =
        (user is Map ? user['id'] ?? user['_id'] ?? user['uuid'] : null) ??
        map['user_id'] ??
        map['userId'];
    return value == null ? _findUserId(map['data']) : '$value';
  }

  static String? _userIdInJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      return claims is Map && claims['sub'] != null ? '${claims['sub']}' : null;
    } catch (_) {
      return null; // not a JWT
    }
  }

  /// The tokens after a refresh. The answer often has no refresh token and no
  /// user, so the known ones stay.
  AuthTokens renewedBy(AuthTokens tokens) => AuthTokens(
    accessToken: tokens.accessToken,
    refreshToken: tokens.refreshToken ?? refreshToken,
    userId: userId ?? tokens.userId,
  );
}
