import 'dart:async';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import '../helpers/error_message_handler.dart';
import 'exception_handler/failure.dart';

/// Base of every rx.dart. It holds the last response of one API call.
///
/// `dataFetcher` states: nothing yet or [empty] = loading, data = success,
/// error = failed. `RxStreamBuilder` turns them into widgets.
///
/// Write one method per request with [fetch], [fetchMore] or [send]. They
/// catch errors, show the message and return true or false.
abstract class RxResponseInt<T> {
  RxResponseInt({required this.empty, required this.dataFetcher}) {
    _all.add(this);
  }

  final T empty;
  final BehaviorSubject<T> dataFetcher;

  static final Set<RxResponseInt> _all = {};

  /// Counts up with every [fetch] and [clean], so late answers can be dropped.
  int _version = 0;

  /// Counts up with every [clean].
  int _session = 0;
  bool _isFetchingMore = false;

  /// Clears every Rx object. Session.logout() calls it.
  static void cleanAll() {
    for (final RxResponseInt rx in _all) {
      rx.clean();
    }
  }

  /// True while data is shown. Do not use `dataFetcher.hasError` for this: it
  /// stays true after the first error, even when data came later.
  bool get hasData =>
      dataFetcher.isLastEventValue && !identical(dataFetcher.value, empty);

  /// Loads data for a screen. When it is called again before the answer
  /// arrives, only the newest call counts. A failed refresh keeps the data
  /// that is already shown.
  @protected
  Future<bool> fetch(Future<T> Function() request) async {
    final int version = ++_version;
    try {
      final T data = await request();
      if (version != _version) return false;
      return await handleSuccessWithReturn(data);
    } catch (error) {
      if (version != _version) return false;
      return await handleErrorWithReturn(error);
    }
  }

  /// Loads the next page and adds it to the shown data with [merge]. Calls
  /// during a running one are ignored. A failure keeps the list.
  @protected
  Future<bool> fetchMore(
    Future<T> Function() request, {
    required T Function(T loaded, T more) merge,
  }) async {
    if (_isFetchingMore || !hasData) return false;
    _isFetchingMore = true;
    final int version = _version;
    try {
      final T more = await request();
      if (version != _version) return false;
      dataFetcher.sink.add(merge(dataFetcher.value, more));
      return true;
    } catch (error) {
      if (version == _version) _showError(error);
      return false;
    } finally {
      _isFetchingMore = false;
    }
  }

  /// Sends data: login, create, update, delete. Every call counts. A failure
  /// shows the message and leaves the stream alone.
  @protected
  Future<bool> send(Future<T> Function() request) async {
    final int session = _session;
    try {
      final T data = await request();
      if (session != _session) return false;
      return await handleSuccessWithReturn(data);
    } catch (error) {
      if (session == _session) _showError(error);
      return false;
    }
  }

  /// Publishes [data]. Override it to do more on success, such as saving the
  /// login, and end with `return super.handleSuccessWithReturn(data);`.
  @protected
  FutureOr<bool> handleSuccessWithReturn(T data) {
    dataFetcher.sink.add(data);
    return true;
  }

  /// Shows the message, and the failed state if there is no data to keep.
  @protected
  FutureOr<bool> handleErrorWithReturn(Object error) {
    if (!hasData) dataFetcher.sink.addError(error);
    _showError(error);
    return false;
  }

  void _showError(Object error) {
    log("$runtimeType: $error");
    // Cancelled on purpose: nothing to tell the user.
    if (Failure.from(error).type == FailureType.cancelled) return;
    ErrorMessageHandler.showErrorToast(error);
  }

  /// Back to the loading state. Answers that are still on their way are
  /// ignored. Use it before loading a different item.
  void clean() {
    _version++;
    _session++;
    dataFetcher.sink.add(empty);
  }

  void dispose() {
    _all.remove(this);
    dataFetcher.close();
  }
}
