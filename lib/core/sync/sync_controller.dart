import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_setup.dart';
import '../auth/session.dart';
import '../errors/error_reporting.dart';
import '../errors/failure.dart';
import '../feature/app_feature.dart';
import '../logging/log.dart';
import '../network/connectivity.dart';
import '../services/app_lifecycle.dart';
import '../utils/timing.dart';
import 'outbox.dart';
import 'sync_cursor_store.dart';
import 'sync_handler.dart';

/// How up to date the data on this device is.
@immutable
final class SyncStatus {
  const SyncStatus({
    this.isEnabled = false,
    this.isSyncing = false,
    this.waiting = 0,
    this.refused = 0,
    this.lastSyncedAt,
    this.failure,
  });

  /// False for an app without a server or without anything to sync.
  final bool isEnabled;
  final bool isSyncing;

  /// Changes that will be sent as soon as possible.
  final int waiting;

  /// Changes the server did not accept. The user has to look at them.
  final int refused;
  final DateTime? lastSyncedAt;

  /// Why the last sync stopped.
  final Failure? failure;

  bool get hasUnsentChanges => waiting + refused > 0;

  SyncStatus copyWith({
    bool? isSyncing,
    int? waiting,
    int? refused,
    DateTime? lastSyncedAt,
    Failure? Function()? failure,
  }) => SyncStatus(
    isEnabled: isEnabled,
    isSyncing: isSyncing ?? this.isSyncing,
    waiting: waiting ?? this.waiting,
    refused: refused ?? this.refused,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    failure: failure == null ? this.failure : failure(),
  );
}

/// Keeps the local database and the server equal.
///
/// It runs by itself: after a change, when the connection is back, when the user
/// returns to the app, after a login, and again after a problem with growing
/// pauses. Call [sync] for "pull to refresh".
///
/// It first sends the outbox, then downloads. When the same record was changed
/// here and on the server, the change on this device wins until it was sent.
/// After that the server decides.
final syncProvider = NotifierProvider<SyncController, SyncStatus>(
  SyncController.new,
);

class SyncController extends Notifier<SyncStatus> {
  static const Backoff _backoff = Backoff(
    first: Duration(seconds: 5),
    max: Duration(minutes: 15),
  );

  /// Collects several fast changes into one sync.
  static const Duration _pause = Duration(seconds: 1);

  /// Returning to the app after a short look somewhere else needs no sync.
  static const Duration _freshFor = Duration(minutes: 1);

  Map<String, SyncHandler> _handlers = const {};
  Timer? _timer;
  Future<bool>? _running;
  bool _runAgain = false;
  int _failures = 0;

  @override
  SyncStatus build() {
    _handlers = {
      for (final feature in ref.watch(featuresProvider))
        for (final handler in feature.syncHandlers(ref))
          handler.collection: handler,
    };
    if (_handlers.isEmpty || !ref.watch(appSetupProvider).config.hasServer) {
      return const SyncStatus();
    }

    final counts = ref.watch(outboxProvider).watchCounts().listen((count) {
      final hasNewChange = count.waiting > state.waiting;
      state = state.copyWith(waiting: count.waiting, refused: count.refused);
      if (hasNewChange) _schedule(_pause);
    });
    ref
      ..onDispose(counts.cancel)
      ..onDispose(() => _timer?.cancel())
      ..listen(onlineProvider, (_, isOnline) {
        if (isOnline) _schedule(Duration.zero);
      })
      ..listen(sessionProvider.select((session) => session.isLoggedIn), (
        _,
        isLoggedIn,
      ) {
        if (isLoggedIn) _schedule(Duration.zero);
      })
      ..listen(appLifecycleProvider, (_, lifecycle) {
        if (lifecycle == AppLifecycleState.resumed && !_isFresh) {
          _schedule(Duration.zero);
        }
      });
    unawaited(_readLastTime());
    _schedule(Duration.zero);
    return const SyncStatus(isEnabled: true);
  }

  /// Sends and downloads now. True when everything is up to date.
  ///
  /// It never throws. The reason of a failure is in [SyncStatus.failure].
  Future<bool> sync() {
    final running = _running;
    if (running != null) {
      _runAgain = true; // something may have changed since it started
      return running;
    }
    return _running = _run().whenComplete(() {
      _running = null;
      if (_runAgain && ref.mounted) {
        _runAgain = false;
        _schedule(_pause);
      }
    });
  }

  /// Downloads everything again, for example when something looks wrong.
  Future<bool> syncFromStart() async {
    await ref.read(syncCursorStoreProvider).reset();
    return sync();
  }

  bool get _isFresh {
    final last = state.lastSyncedAt;
    return last != null && clock.now().difference(last) < _freshFor;
  }

  bool get _isAllowed =>
      state.isEnabled &&
      ref.read(onlineProvider) &&
      (ref.read(sessionProvider).isLoggedIn ||
          !ref.read(appSetupProvider).api.syncNeedsLogin);

  Future<void> _readLastTime() async {
    final last = await ref.read(syncCursorStoreProvider).lastSyncedAt();
    if (ref.mounted && state.lastSyncedAt == null) {
      state = state.copyWith(lastSyncedAt: last);
    }
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, sync);
  }

  Future<bool> _run() async {
    if (!_isAllowed) return false;
    _timer?.cancel();
    state = state.copyWith(isSyncing: true);

    // After a logout, data of the old user must not arrive any more.
    final user = ref.read(sessionProvider).userId;
    bool mayContinue() =>
        ref.mounted && _isAllowed && ref.read(sessionProvider).userId == user;

    Failure? failure;
    try {
      await _push(mayContinue);
      await _pull(mayContinue);
      _failures = 0;
    } catch (error, stackTrace) {
      failure = Failure.from(error);
      ErrorReporting.report(failure, stackTrace, reason: 'Sync stopped');
    }
    if (!ref.mounted) return false;
    if (failure != null) {
      _schedule(failure.retryAfter ?? _backoff.delay(++_failures));
    }
    final isDone = failure == null && mayContinue();
    state = state.copyWith(
      isSyncing: false,
      failure: () => failure,
      lastSyncedAt: isDone ? clock.now() : null,
    );
    return isDone;
  }

  Future<void> _push(bool Function() mayContinue) async {
    final outbox = ref.read(outboxProvider);
    while (mayContinue()) {
      final entry = await outbox.next(_handlers.keys.toSet());
      if (entry == null) return;
      await outbox.markTried(entry);
      try {
        await _handlers[entry.collection]!.push(entry);
        await outbox.remove(entry);
      } catch (error, stackTrace) {
        final failure = Failure.from(error);
        final isAboutLogin =
            failure.type == FailureType.sessionExpired ||
            failure.type == FailureType.unauthorised;
        if (failure.canRetry || isAboutLogin) {
          // Every other change would fail as well.
          await outbox.saveFailure(entry, failure);
          rethrow;
        }
        await outbox.refuse(entry, failure);
        ErrorReporting.report(
          failure,
          stackTrace,
          reason: '${entry.collection} ${entry.action.name} was refused',
        );
      }
    }
  }

  Future<void> _pull(bool Function() mayContinue) async {
    final cursors = ref.read(syncCursorStoreProvider);
    Object? firstError;
    for (final MapEntry(key: collection, value: handler) in _handlers.entries) {
      try {
        var hasMore = true;
        while (hasMore && mayContinue()) {
          final cursor = await cursors.read(collection);
          final result = await handler.pull(cursor);
          if (!mayContinue()) return;
          await cursors.save(collection, result.cursor ?? cursor);
          hasMore = result.hasMore;
        }
      } catch (error) {
        // No connection affects all, a refused collection only itself.
        if (Failure.from(error).canRetry) rethrow;
        Log.w('$collection was not downloaded', tag: 'sync', error: error);
        firstError ??= error;
      }
    }
    // ignore: only_throw_errors, it is the original error
    if (firstError != null) throw firstError;
  }
}
