import 'dart:convert';

import 'package:dio/dio.dart';

import '../logging/log.dart';
import '../logging/redact.dart';

/// Writes requests and answers to the log. Only used while developing, and it
/// never writes tokens or passwords.
final class NetworkLogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    Log.d(
      '→ ${_name(options)}\n'
      'headers: ${redact(options.headers)}\n'
      'body: ${_text(options.data)}',
      tag: 'network',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    Log.d(
      '← ${response.statusCode} ${_name(response.requestOptions)}\n'
      '${_text(response.data)}',
      tag: 'network',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    Log.d(
      '✗ ${err.response?.statusCode ?? err.type.name} '
      '${_name(err.requestOptions)}\n'
      '${_text(err.response?.data ?? err.error ?? err.message)}',
      tag: 'network',
    );
    handler.next(err);
  }

  String _name(RequestOptions options) => '${options.method} ${options.uri}';

  String _text(Object? body) {
    if (body is FormData) {
      final files = body.files.map((file) => file.value.filename).toList();
      return 'form ${redact(Map.fromEntries(body.fields))}, files: $files';
    }
    if (body is List<int>) return '${body.length} bytes';
    try {
      return const JsonEncoder.withIndent('  ').convert(redact(body));
    } catch (_) {
      return '$body'; // not JSON, such as a stream
    }
  }
}
