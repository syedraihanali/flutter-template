import 'dart:async';
import 'dart:io' show SocketException;

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DriftWrappedException;
// Errors of the database arrive in it, because the database has its own isolate.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sqlite3/common.dart' show SqliteException;

enum FailureType {
  noInternet,
  timeout,
  cancelled,

  /// The login ended. The user has to log in again.
  sessionExpired,

  /// The login details are wrong.
  unauthorised,
  forbidden,
  notFound,
  conflict,
  validation,
  tooLarge,
  tooManyRequests,
  maintenance,
  server,

  /// The server answered with something the app does not understand.
  badData,

  /// The server does not support this version of the app any more.
  outdatedApp,

  /// This build has no server address, see `AppConfig.apiUrl`.
  noServer,

  /// The device could not read or save data.
  storage,

  /// The user did not allow something, such as the camera.
  permission,
  unknown,
}

/// The one error type of the app.
///
/// Repositories throw it, controllers keep it in an `AsyncValue`, and the
/// screens show `failure.text(context.l10n)`. [Failure.from] turns anything
/// that was thrown into a [type] for the code.
final class Failure implements Exception {
  const Failure(
    this.type, {
    this.serverMessage,
    this.statusCode,
    this.fields = const {},
    this.retryAfter,
    this.cause,
  });

  factory Failure.from(Object error) => switch (error) {
    Failure() => error,
    DioException() => _fromDio(error),
    TimeoutException() => Failure(FailureType.timeout, cause: error),
    FormatException() ||
    TypeError() => Failure(FailureType.badData, cause: error),
    DriftWrappedException() ||
    DriftRemoteException() ||
    SqliteException() => Failure(FailureType.storage, cause: error),
    SocketException() => Failure(FailureType.noInternet, cause: error),
    _ => Failure(FailureType.unknown, cause: error),
  };

  final FailureType type;

  /// The reason the server gave, already readable for the user.
  final String? serverMessage;

  final int? statusCode;

  /// The first message for each input field the server refused:
  /// `{'email': 'This email is already used.'}`.
  final Map<String, String> fields;

  /// How long the server wants the app to wait.
  final Duration? retryAfter;

  /// The original error, for the log.
  final Object? cause;

  /// Whether the same request may work later without any change.
  bool get canRetry => switch (type) {
    FailureType.noInternet ||
    FailureType.timeout ||
    FailureType.cancelled ||
    FailureType.tooManyRequests ||
    FailureType.maintenance ||
    FailureType.server => true,
    _ => false,
  };

  /// Whether the server could not be reached at all.
  bool get isOffline =>
      type == FailureType.noInternet || type == FailureType.timeout;

  /// Whether this points to a mistake in the app or the server, so developers
  /// should hear about it.
  bool get isUnexpected => switch (type) {
    FailureType.badData || FailureType.storage || FailureType.unknown => true,
    _ => false,
  };

  static Failure _fromDio(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => Failure(
      FailureType.timeout,
      cause: error,
    ),
    DioExceptionType.connectionError => Failure(
      FailureType.noInternet,
      cause: error,
    ),
    DioExceptionType.cancel => Failure(FailureType.cancelled, cause: error),
    DioExceptionType.badResponse => _fromResponse(error),
    _ => switch (error.error) {
      // The real reason is inside, such as a lost connection.
      final Object inner when inner is! DioException => Failure.from(inner),
      _ => Failure(FailureType.unknown, cause: error),
    },
  };

  static Failure _fromResponse(DioException error) {
    final response = error.response;
    final code = response?.statusCode ?? 0;
    final wasLoggedIn = error.requestOptions.headers.containsKey(
      'Authorization',
    );
    final body = response?.data;
    return Failure(
      switch (code) {
        400 || 422 => FailureType.validation,
        401 when wasLoggedIn => FailureType.sessionExpired,
        401 => FailureType.unauthorised,
        403 => FailureType.forbidden,
        404 || 410 => FailureType.notFound,
        408 => FailureType.timeout,
        409 => FailureType.conflict,
        413 => FailureType.tooLarge,
        426 => FailureType.outdatedApp,
        429 => FailureType.tooManyRequests,
        503 => FailureType.maintenance,
        >= 500 => FailureType.server,
        _ => FailureType.unknown,
      },
      serverMessage: messageIn(body),
      fields: code == 400 || code == 422 ? fieldsIn(body) : const {},
      statusCode: code,
      retryAfter: _retryAfter(response),
      cause: error,
    );
  }

  static Duration? _retryAfter(Response<dynamic>? response) {
    final seconds = int.tryParse(response?.headers.value('retry-after') ?? '');
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }

  /// The reason in the answer of a server, or null. Understands the usual
  /// shapes: `{"message": "..."}`, `{"error": {"message": "..."}}` and
  /// `{"errors": {"email": ["..."]}}`.
  static String? messageIn(Object? body) {
    if (body is! Map) return null;
    // Field errors say more than "The given data was invalid."
    for (final key in const ['errors', 'message', 'error', 'detail', 'msg']) {
      final text = _firstText(body[key]);
      if (text != null) return text;
    }
    return null;
  }

  /// The first message of every field. Understands
  /// `{"errors": {"email": ["..."]}}`,
  /// `{"errors": [{"field": "email", "message": "..."}]}` and a plain
  /// `{"email": ["..."]}`.
  static Map<String, String> fieldsIn(Object? body) {
    if (body is! Map) return const {};
    final errors = body['errors'] ?? body['fields'];
    final fields = <String, String>{};
    if (errors is List) {
      for (final item in errors.whereType<Map<Object?, Object?>>()) {
        final name = item['field'] ?? item['path'] ?? item['param'];
        final text = _firstText(item['message'] ?? item['msg']);
        if (name is String && text != null) fields[name] ??= text;
      }
      return fields;
    }
    final source = errors is Map ? errors : body;
    for (final MapEntry(:key, :value) in source.entries) {
      // Outside of "errors" only a list of texts is clearly a field.
      if (errors is! Map && value is! List) continue;
      final text = _firstText(value);
      if (text != null) fields['$key'] = text;
    }
    return fields;
  }

  static String? _firstText(Object? value) {
    switch (value) {
      case String():
        final text = value.trim();
        // An HTML page or a stack trace is not for the user.
        final isReadable =
            text.isNotEmpty && text.length <= 300 && !text.startsWith('<');
        return isReadable ? text : null;
      case List():
        for (final item in value) {
          final text = _firstText(item);
          if (text != null) return text;
        }
        return null;
      case Map():
        return _firstText(value['message']) ??
            _firstText(value['msg']) ??
            _firstText(value['detail']) ??
            _firstText(value.values.toList());
      default:
        return null;
    }
  }

  @override
  String toString() {
    final code = statusCode == null ? '' : ' $statusCode';
    final reason = serverMessage ?? cause;
    return 'Failure(${type.name}$code)${reason == null ? '' : ': $reason'}';
  }
}
