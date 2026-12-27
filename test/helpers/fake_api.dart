import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:template_flutter/networks/dio/dio.dart';

/// Answers every request from [reply], so a test runs the real
/// api.dart → rx.dart → screen path without a network.
///
/// ```dart
/// final FakeApi server = FakeApi((request) => (200, {'data': []}));
/// ```
class FakeApi implements HttpClientAdapter {
  FakeApi(this.reply) {
    DioSingleton.instance.create();
    DioSingleton.instance.dio.httpClientAdapter = this;
  }

  /// Returns the status code and the body: a Map or List is sent as JSON, a
  /// String as it is. It may be async, or throw to act as a lost connection.
  FutureOr<(int, Object)> Function(RequestOptions request) reply;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final (int status, Object body) = await reply(options);
    return ResponseBody.fromString(
      body is String ? body : json.encode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
