import 'package:dio/dio.dart';
import '../../helpers/session.dart';
import '../endpoints.dart';

/// Sends the login token and handles its end (401):
///
/// 1. With a refresh token: get a new access token once, then repeat the
///    request. The screen does not notice.
/// 2. Without one, or when the server refuses it: [Session.logout].
///
/// A 401 on a request without a token, such as a wrong password, is a normal
/// error.
final class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio);

  static const String _header = "Authorization";
  static const String _noToken = "noToken";
  static const String _isRetry = "isRetry";

  final Dio _dio;

  /// Shared by all requests that fail at the same moment.
  Future<bool>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String? token = Session.accessToken;
    options.headers.remove(_header);
    // A full URL to another server must never receive the token.
    final bool isOurServer =
        options.uri.origin == Uri.parse(options.baseUrl).origin;
    if (token != null && isOurServer && options.extra[_noToken] != true) {
      options.headers[_header] = "Bearer $token";
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final RequestOptions request = err.requestOptions;
    final dynamic sent = request.headers[_header];
    if (err.response?.statusCode != 401 || sent == null) {
      return handler.next(err);
    }

    try {
      // Another request may have renewed the token in the meantime.
      final bool isOldToken = sent != "Bearer ${Session.accessToken}";
      final bool canRetry = request.extra[_isRetry] != true &&
          Session.accessToken != null &&
          (isOldToken || await _refreshOnce());

      if (!canRetry) {
        if (sent == "Bearer ${Session.accessToken}") {
          await Session.logout(message: "Please log in again.");
        }
        return handler.next(err);
      }

      if (request.data is Stream) return handler.next(err); // already used up
      if (request.data is FormData) {
        request.data = (request.data as FormData).clone();
      }
      request.extra[_isRetry] = true;
      handler.resolve(await _dio.fetch(request));
    } on DioException catch (error) {
      handler.next(error);
    } catch (error, stackTrace) {
      handler.next(DioException(
          requestOptions: request, error: error, stackTrace: stackTrace));
    }
  }

  Future<bool> _refreshOnce() => _refreshing ??=
      _refresh().whenComplete(() => _refreshing = null);

  /// True when there is a new access token, false when the user must log in.
  /// Throws when the server could not be reached: the user stays logged in.
  Future<bool> _refresh() async {
    try {
      final String? refreshToken = Session.refreshToken;
      if (refreshToken == null) return false;

      // Change the body here if the backend expects something else.
      final Response response = await _dio.post(
        Endpoints.refreshToken(),
        data: {"refresh_token": refreshToken},
        options: Options(extra: {_noToken: true}),
      );

      // Logged out while waiting: do not bring the session back.
      if (Session.refreshToken != refreshToken) return false;
      return await Session.saveFrom(response.data);
    } on DioException catch (error) {
      final int code = error.response?.statusCode ?? 0;
      final bool isRefused =
          code >= 400 && code < 500 && code != 408 && code != 429;
      if (isRefused) return false;
      rethrow;
    }
  }
}
