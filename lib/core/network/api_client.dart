import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_setup.dart';
import '../auth/session.dart';
import '../config/app_version.dart';
import '../errors/failure.dart';
import '../l10n/language.dart';
import 'api_settings.dart';
import 'auth_interceptor.dart';
import 'json.dart';
import 'log_interceptor.dart';
import 'retry_interceptor.dart';

/// A file for [ApiClient.upload].
@immutable
final class UploadFile {
  const UploadFile(this.field, this.path, {this.name});

  /// The name the server expects, such as `photo`.
  final String field;

  /// Where the file is on the device.
  final String path;

  /// The file name the server sees. Without it, the name from [path].
  final String? name;
}

/// Talks to the server. Repositories use it, screens never do.
///
/// Every method returns the answer as [Json] and throws only a [Failure].
/// The login token, renewing it, repeating after a short problem and logging
/// happen by themselves.
///
/// ```dart
/// final json = await _api.get('/orders', query: {'page': 1});
/// return json.getList('data', Order.fromJson);
/// ```
final class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenSource session,
    ApiSettings settings = const ApiSettings(),
    Map<String, String> Function()? headers,
    this._onOutdated,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: settings.connectTimeout,
           receiveTimeout: settings.receiveTimeout,
           sendTimeout: settings.sendTimeout,
           headers: {'Accept': 'application/json', ...settings.headers},
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.addAll([
      if (headers != null)
        InterceptorsWrapper(
          onRequest: (options, handler) {
            headers().forEach(
              (key, value) => options.headers.putIfAbsent(key, () => value),
            );
            handler.next(options);
          },
        ),
      AuthInterceptor(_dio, session, settings),
      RetryInterceptor(_dio, maxRetries: settings.maxRetries),
      if (kDebugMode) NetworkLogInterceptor(),
    ]);
  }

  final Dio _dio;

  /// Runs when the server does not support this version of the app any more.
  final void Function()? _onOutdated;
  final Set<CancelToken> _running = {};

  bool get hasServer => _dio.options.baseUrl.isNotEmpty;

  Future<Json> get(
    String path, {
    Map<String, Object?> query = const {},
    CancelToken? cancelToken,
  }) => _json('GET', path, query: query, cancelToken: cancelToken);

  /// Pass an [idempotencyKey] when sending twice would hurt, such as a payment.
  /// The server has to support the `Idempotency-Key` header.
  Future<Json> post(
    String path, {
    Object? data,
    String? idempotencyKey,
    CancelToken? cancelToken,
  }) => _json(
    'POST',
    path,
    data: data,
    idempotencyKey: idempotencyKey,
    cancelToken: cancelToken,
  );

  Future<Json> put(String path, {Object? data, String? idempotencyKey}) =>
      _json('PUT', path, data: data, idempotencyKey: idempotencyKey);

  Future<Json> patch(String path, {Object? data, String? idempotencyKey}) =>
      _json('PATCH', path, data: data, idempotencyKey: idempotencyKey);

  Future<Json> delete(String path, {Object? data, String? idempotencyKey}) =>
      _json('DELETE', path, data: data, idempotencyKey: idempotencyKey);

  /// Sends files together with [fields]. [onProgress] goes from 0 to 1.
  Future<Json> upload(
    String path, {
    required List<UploadFile> files,
    Map<String, Object?> fields = const {},
    String method = 'POST',
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      for (final MapEntry(:key, :value) in fields.entries) key: ?value,
    });
    try {
      for (final file in files) {
        form.files.add(
          MapEntry(
            file.field,
            await MultipartFile.fromFile(file.path, filename: file.name),
          ),
        );
      }
    } catch (error) {
      throw Failure(FailureType.storage, cause: error);
    }
    return _json(
      method,
      path,
      data: form,
      cancelToken: cancelToken,
      onSend: _share(onProgress),
    );
  }

  /// Saves a file to [savePath]. [url] may be a path of our server or a full
  /// address. [onProgress] goes from 0 to 1, if the server tells the size.
  Future<void> download(
    String url,
    String savePath, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) => _run(
    url,
    cancelToken,
    (token) => _dio.download(
      url,
      savePath,
      cancelToken: token,
      onReceiveProgress: _share(onProgress),
    ),
  );

  /// Stops every running request. Later requests work normally.
  void cancelAll() {
    for (final token in _running.toList()) {
      token.cancel();
    }
  }

  void close() => _dio.close(force: true);

  Future<Json> _json(
    String method,
    String path, {
    Object? data,
    Map<String, Object?> query = const {},
    String? idempotencyKey,
    CancelToken? cancelToken,
    ProgressCallback? onSend,
  }) async {
    final response = await _run(
      path,
      cancelToken,
      (token) => _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: {
          for (final MapEntry(:key, :value) in query.entries) key: ?value,
        },
        cancelToken: token,
        onSendProgress: onSend,
        options: Options(
          method: method,
          headers: {idempotencyHeader: ?idempotencyKey},
        ),
      ),
    );
    return jsonOf(response);
  }

  Future<T> _run<T>(
    String path,
    CancelToken? cancelToken,
    Future<T> Function(CancelToken token) send,
  ) async {
    if (!hasServer && !path.startsWith('http')) {
      throw const Failure(FailureType.noServer);
    }
    final token = cancelToken ?? CancelToken();
    _running.add(token);
    try {
      return await send(token);
    } catch (error, stackTrace) {
      final failure = Failure.from(error);
      if (failure.type == FailureType.outdatedApp) _onOutdated?.call();
      Error.throwWithStackTrace(failure, stackTrace);
    } finally {
      _running.remove(token);
    }
  }

  static ProgressCallback? _share(void Function(double)? onProgress) =>
      onProgress == null
      ? null
      : (done, total) {
          if (total > 0) onProgress((done / total).clamp(0, 1));
        };

  /// The body as [Json], whatever the server sent:
  /// - an object: as it is
  /// - a list: `{"data": [...]}`
  /// - nothing, which is common after a delete: `{}`
  ///
  /// Throws the server's message when the body says it failed although the
  /// status code is 2xx: `"success": false`, or `"status": false` together with
  /// a message.
  @visibleForTesting
  static Json jsonOf(Response<dynamic> response) {
    Object? body = response.data;
    if (body is String && body.trim().isNotEmpty) {
      try {
        body = jsonDecode(body); // JSON sent with a wrong content type
      } on FormatException catch (error) {
        throw Failure(FailureType.badData, cause: error);
      }
    }
    if (body == null || body is String) return {};
    if (body is List) return {'data': body};
    if (body is! Map) {
      throw Failure(FailureType.badData, cause: body.runtimeType);
    }

    final message = Failure.messageIn(body);
    if (body['success'] == false ||
        (body['status'] == false && message != null)) {
      throw Failure(
        FailureType.validation,
        serverMessage: message,
        fields: Failure.fieldsIn(body['errors'] is Map ? body : null),
        statusCode: response.statusCode,
      );
    }
    return Json.from(body);
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final setup = ref.watch(appSetupProvider);
  final client = ApiClient(
    baseUrl: setup.config.apiUrl,
    settings: setup.api,
    // Read when needed, never watched: a new token must not create a new client
    // in the middle of a request.
    session: ref.read(sessionProvider.notifier),
    headers: () => ref.read(requestHeadersProvider),
    onOutdated: () => ref.read(updateRequiredProvider.notifier).require(),
    adapter: ref.watch(httpAdapterProvider),
  );
  ref.onDispose(client.close);
  return client;
});

/// Sends the requests. Null uses the network, tests put a fake server here.
final httpAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

/// Headers that depend on the running app: language and version. The server can
/// answer in the right language and knows which versions are in use.
final requestHeadersProvider = Provider<Map<String, String>>(
  (ref) => {
    'Accept-Language': ref.watch(languageTagProvider),
    'X-App-Version': ref.watch(appVersionProvider).name,
  },
);
