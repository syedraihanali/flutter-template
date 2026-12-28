import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// What the fake server answers: the status code and the body. A Map or a List
/// is sent as JSON, a String as it is.
typedef Answer = (int status, Object body);

/// A server in memory. Tests then run the real network code without a network.
///
/// ```dart
/// final server = FakeServer((request) => switch (request.path) {
///   '/orders' => (200, {'data': []}),
///   _ => (404, {}),
/// });
/// ```
final class FakeServer implements HttpClientAdapter {
  FakeServer([this.answer = _nothing]);

  /// May be async, and may throw to act like a broken connection.
  FutureOr<Answer> Function(RequestOptions request) answer;

  /// Every request that arrived, the oldest first.
  final List<RequestOptions> requests = [];

  /// Acts like a phone without internet.
  bool isOffline = false;

  /// Sent with the next answers, such as `retry-after`.
  Map<String, String> headers = {};

  /// The requests as `GET /orders`.
  List<String> get log => [
    for (final request in requests) '${request.method} ${request.path}',
  ];

  static Answer _nothing(RequestOptions request) => (404, <String, Object>{});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (isOffline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
        error: const SocketException('offline'),
      );
    }
    requests.add(options);
    final (status, body) = await answer(options);
    return ResponseBody.fromString(
      body is String ? body : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        for (final MapEntry(:key, :value) in headers.entries) key: [value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
