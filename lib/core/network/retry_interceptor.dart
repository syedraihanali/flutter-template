import 'package:dio/dio.dart';

import '../utils/timing.dart';

/// The header that lets a server recognise a repeated request.
const idempotencyHeader = 'Idempotency-Key';

/// Repeats a request that failed for a moment: the server was busy, restarting
/// or did not answer in time.
///
/// Only when repeating is safe. A GET never changes anything, and PUT and
/// DELETE have the same result twice. A POST or PATCH could create two orders,
/// so it needs an idempotency key.
///
/// "No internet" is not repeated here. The screen shows saved data at once, and
/// changes wait in the outbox.
final class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {required this.maxRetries});

  static const String _count = 'retryCount';
  static const Backoff _backoff = Backoff(
    first: Duration(milliseconds: 400),
    max: Duration(seconds: 5),
  );

  final Dio _dio;
  final int maxRetries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final count = request.extra[_count] as int? ?? 0;
    final delay = _delayBefore(err, count + 1);
    if (count >= maxRetries || delay == null || !_isSafe(request)) {
      return handler.next(err);
    }

    await Future<void>.delayed(delay);
    if (request.cancelToken?.isCancelled ?? false) return handler.next(err);
    try {
      if (request.data case final FormData form) request.data = form.clone();
      request.extra[_count] = count + 1;
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  /// Null when another try would not help.
  Duration? _delayBefore(DioException error, int attempt) {
    final isTimeout =
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout;
    final response = error.response;
    final isBusy = const [429, 502, 503, 504].contains(response?.statusCode);
    if (!isTimeout && !isBusy) return null;

    final wanted = int.tryParse(response?.headers.value('retry-after') ?? '');
    if (wanted == null) return _backoff.delay(attempt);
    // Nobody waits a minute in front of a spinner.
    return wanted <= 5 ? Duration(seconds: wanted) : null;
  }

  bool _isSafe(RequestOptions request) =>
      request.data is! Stream &&
      (const ['GET', 'HEAD', 'PUT', 'DELETE'].contains(request.method) ||
          request.headers.containsKey(idempotencyHeader));
}
