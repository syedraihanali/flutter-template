import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';

enum FailureType {
  noInternet,
  timeout,
  cancelled,
  unauthorised,
  forbidden,
  notFound,
  validation,
  tooManyRequests,
  server,
  badData,
  unknown,
}

/// The one error type of the app. [Failure.from] turns anything that was
/// thrown into a type for the code and a [message] for the user.
final class Failure implements Exception {
  const Failure(this.type, this.message, {this.statusCode});

  factory Failure.from(Object error) => switch (error) {
        Failure() => error,
        DioException() => _fromDio(error),
        TimeoutException() => _timeout,
        SocketException() => _noInternet,
        FormatException() || TypeError() => badData,
        _ => _unknown,
      };

  final FailureType type;
  final String message;
  final int? statusCode;

  static const Failure badData =
      Failure(FailureType.badData, "Unexpected data received.");
  static const Failure _timeout = Failure(FailureType.timeout,
      "Request timed out. Please check your connection.");
  static const Failure _noInternet = Failure(FailureType.noInternet,
      "No internet connection. Please check your network.");
  static const Failure _unknown = Failure(
      FailureType.unknown, "Something went wrong. Please try again.");

  static Failure _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return _timeout;
      case DioExceptionType.connectionError:
        return _noInternet;
      case DioExceptionType.cancel:
        return const Failure(
            FailureType.cancelled, "Request was cancelled.");
      case DioExceptionType.badCertificate:
        return const Failure(
            FailureType.unknown, "Security certificate error.");
      case DioExceptionType.badResponse:
        return _fromResponse(error);
      default:
        // The real reason is inside, such as a lost connection.
        final Object? cause = error.error;
        return cause == null || cause is DioException
            ? _unknown
            : Failure.from(cause);
    }
  }

  static Failure _fromResponse(DioException error) {
    final int code = error.response?.statusCode ?? 0;
    final bool wasLoggedIn =
        error.requestOptions.headers.containsKey("Authorization");

    final (FailureType type, String text) = switch (code) {
      400 => (FailureType.validation, "Bad request."),
      401 when wasLoggedIn => (
          FailureType.unauthorised,
          "Session expired. Please log in again."
        ),
      401 => (
          FailureType.unauthorised,
          "Please check your login details and try again."
        ),
      403 => (FailureType.forbidden, "Access denied."),
      404 => (FailureType.notFound, "Resource not found."),
      408 => (FailureType.timeout, _timeout.message),
      409 => (FailureType.validation, "Conflict occurred."),
      413 => (FailureType.validation, "This file is too large."),
      422 => (FailureType.validation, "Validation failed."),
      429 => (
          FailureType.tooManyRequests,
          "Too many requests. Please wait a moment."
        ),
      503 => (
          FailureType.server,
          "Service under maintenance. Please try again later."
        ),
      >= 500 => (
          FailureType.server,
          "Server error. Please try again later."
        ),
      _ => (FailureType.unknown, "Something went wrong ($code)."),
    };
    return Failure(
      type,
      serverMessage(error.response?.data) ?? text,
      statusCode: code,
    );
  }

  /// The reason the server gave, or null. Understands the usual shapes:
  /// `{"message": "..."}`, `{"error": {"message": "..."}}`,
  /// `{"errors": {"email": ["..."]}}`.
  static String? serverMessage(dynamic body) {
    if (body is! Map) return null;
    // Field errors say more than "The given data was invalid."
    for (final String key in const [
      "errors",
      "message",
      "error",
      "detail",
      "msg"
    ]) {
      final String? text = _firstText(body[key]);
      if (text != null) return text;
    }
    return null;
  }

  static String? _firstText(dynamic value) {
    switch (value) {
      case String():
        final String text = value.trim();
        // An HTML page or a stack trace is not for the user.
        final bool isReadable =
            text.isNotEmpty && text.length <= 300 && !text.startsWith("<");
        return isReadable ? text : null;
      case List():
        for (final dynamic item in value) {
          final String? text = _firstText(item);
          if (text != null) return text;
        }
        return null;
      case Map():
        return _firstText(value["message"]) ??
            _firstText(value["detail"]) ??
            _firstText(value.values.toList());
      default:
        return null;
    }
  }

  @override
  String toString() => "Failure(${type.name}, $statusCode): $message";
}
