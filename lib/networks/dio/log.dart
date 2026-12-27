import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';

/// Prints requests and responses. Only added in debug builds, and it never
/// prints the login token.
final class Logger extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log("→ ${options.method} ${options.uri}\n"
        "headers: ${_headers(options.headers)}\n"
        "body: ${_text(options.data)}");
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log("← ${response.statusCode} ${_name(response.requestOptions)}\n"
        "${_text(response.data)}");
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log("✗ ${err.response?.statusCode ?? err.type.name} "
        "${_name(err.requestOptions)}\n"
        "${_text(err.response?.data ?? err.error ?? err.message)}");
    handler.next(err);
  }

  String _name(RequestOptions options) => "${options.method} ${options.uri}";

  Map<String, dynamic> _headers(Map<String, dynamic> headers) => {
        for (final MapEntry<String, dynamic> entry in headers.entries)
          entry.key: entry.key.toLowerCase() == "authorization"
              ? "(hidden)"
              : entry.value,
      };

  String _text(dynamic body) {
    if (body is FormData) {
      return "form ${body.fields}, files: "
          "${body.files.map((file) => file.value.filename).toList()}";
    }
    if (body is List<int>) return "${body.length} bytes";
    try {
      return const JsonEncoder.withIndent("  ").convert(body);
    } catch (_) {
      return "$body"; // not JSON, such as a stream
    }
  }
}
