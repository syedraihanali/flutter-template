import 'package:dio/dio.dart';

import '../auth/auth_tokens.dart';
import '../utils/mutex.dart';
import 'api_settings.dart';

/// What the network layer has to know about the login.
abstract interface class TokenSource {
  String? get accessToken;
  String? get refreshToken;

  /// Stores renewed tokens. False when the user logged out in the meantime or
  /// logged in again, so [usedRefreshToken] is no longer the current one.
  Future<bool> renew(AuthTokens tokens, {required String usedRefreshToken});

  /// The server does not accept the login any more.
  Future<void> expire();
}

/// Sends the login token and handles its end (401):
///
/// 1. With a refresh token: get a new access token once, then repeat the
///    request. The screen does not notice.
/// 2. Without one, or when the server refuses it: [TokenSource.expire].
///
/// A 401 on a request without a token, such as a wrong password, is a normal
/// error.
final class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._session, this._settings);

  static const String _header = 'Authorization';
  static const String _noToken = 'noToken';
  static const String _isRepeated = 'isRepeated';

  final Dio _dio;
  final TokenSource _session;
  final ApiSettings _settings;

  /// Shared by all requests that fail at the same moment.
  final SingleFlight<bool> _refresh = SingleFlight();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _session.accessToken;
    options.headers.remove(_header);
    // A full address of another server must never receive the token.
    final isOurServer = options.uri.origin == Uri.parse(options.baseUrl).origin;
    if (token != null && isOurServer && options.extra[_noToken] != true) {
      options.headers[_header] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final sent = request.headers[_header];
    if (err.response?.statusCode != 401 || sent == null) {
      return handler.next(err);
    }

    try {
      // Another request may have renewed the token in the meantime.
      final isOldToken = sent != 'Bearer ${_session.accessToken}';
      final canRepeat =
          request.extra[_isRepeated] != true &&
          _session.accessToken != null &&
          (isOldToken || await _refresh.run(_renewToken));

      if (!canRepeat) {
        if (sent == 'Bearer ${_session.accessToken}') await _session.expire();
        return handler.next(err);
      }

      if (request.data is Stream) return handler.next(err); // already used up
      if (request.data case final FormData form) request.data = form.clone();
      request.extra[_isRepeated] = true;
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (error) {
      handler.next(error);
    } catch (error, stackTrace) {
      handler.next(
        DioException(
          requestOptions: request,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  /// True when there is a new access token, false when the user must log in.
  /// Throws when the server could not be reached: the user stays logged in.
  Future<bool> _renewToken() async {
    final refreshToken = _session.refreshToken;
    if (refreshToken == null) return false;
    try {
      final response = await _dio.post<dynamic>(
        _settings.refreshPath,
        data: _settings.refreshBody(refreshToken),
        options: Options(extra: {_noToken: true}),
      );
      final tokens = AuthTokens.find(response.data);
      return tokens != null &&
          await _session.renew(tokens, usedRefreshToken: refreshToken);
    } on DioException catch (error) {
      final code = error.response?.statusCode ?? 0;
      final isRefused = code >= 400 && code < 500 && code != 408 && code != 429;
      if (isRefused) return false;
      rethrow;
    }
  }
}
