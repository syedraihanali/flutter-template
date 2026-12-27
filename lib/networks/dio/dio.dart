import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../endpoints.dart';
import '../exception_handler/failure.dart';
import 'auth_interceptor.dart';
import 'log.dart';

/// The one HTTP client. Use the functions below, not [dio] itself.
final class DioSingleton {
  static final DioSingleton _singleton = DioSingleton._internal();
  DioSingleton._internal();
  static DioSingleton get instance => _singleton;

  late Dio dio;
  final List<CancelToken> _running = [];

  /// Called once in main(). The login token is not set here: AuthInterceptor
  /// reads it from the storage for every request.
  void create() {
    dio = Dio(
      BaseOptions(
        baseUrl: url,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(minutes: 2), // room for uploads
        headers: {"Accept": "application/json"},
      ),
    );
    dio.interceptors.add(AuthInterceptor(dio));
    if (kDebugMode) dio.interceptors.add(Logger());
  }

  /// Stops every running request. Later requests work normally.
  void cancelAll() {
    for (final CancelToken token in _running.toList()) {
      token.cancel();
    }
  }
}

/// Every request goes through here. Use it directly for the rare options:
/// upload progress, extra headers, or a [cancelToken] to stop one request.
///
/// Throws for every status code outside 200-299.
Future<Response> requestHttp(
  String method,
  String path, {
  dynamic data,
  Map<String, dynamic>? query,
  Map<String, dynamic>? headers,
  CancelToken? cancelToken,
  ProgressCallback? onSendProgress,
}) async {
  final DioSingleton client = DioSingleton.instance;
  final CancelToken token = cancelToken ?? CancelToken();
  client._running.add(token);
  try {
    return await client.dio.request(
      path,
      data: data,
      queryParameters: {
        for (final MapEntry<String, dynamic> entry in (query ?? {}).entries)
          if (entry.value != null) entry.key: entry.value,
      },
      cancelToken: token,
      onSendProgress: onSendProgress,
      options: Options(method: method, headers: headers),
    );
  } finally {
    client._running.remove(token);
  }
}

Future<Response> getHttp(String path, [Map<String, dynamic>? query]) =>
    requestHttp("GET", path, query: query);

Future<Response> postHttp(String path, [dynamic data]) =>
    requestHttp("POST", path, data: data);

Future<Response> putHttp(String path, [dynamic data]) =>
    requestHttp("PUT", path, data: data);

Future<Response> patchHttp(String path, [dynamic data]) =>
    requestHttp("PATCH", path, data: data);

Future<Response> deleteHttp(String path, [dynamic data]) =>
    requestHttp("DELETE", path, data: data);

extension ResponseToMap on Response {
  /// The body as a Map, whatever the server sent:
  /// - an object: as it is
  /// - a list: `{"data": [...]}`
  /// - nothing (common after a delete): `{}`
  ///
  /// Throws a [Failure] with the server's message when the body says it failed
  /// although the status code is 2xx: `"success": false`, or `"status": false`
  /// together with a message.
  Map<String, dynamic> toMap() {
    dynamic body = data;
    if (body is String && body.trim().isNotEmpty) {
      body = json.decode(body); // JSON sent with a wrong content type
    }
    if (body == null || body is String) return {};
    if (body is List) return {"data": body};
    if (body is! Map) throw Failure.badData;

    final String? message = Failure.serverMessage(body);
    if (body["success"] == false ||
        (body["status"] == false && message != null)) {
      throw Failure(
        FailureType.validation,
        message ?? "Something went wrong. Please try again.",
        statusCode: statusCode,
      );
    }
    return Map<String, dynamic>.from(body);
  }
}
