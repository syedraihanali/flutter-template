import 'dart:collection';
import 'dart:developer' as developer;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

/// One line of the log.
@immutable
final class LogEntry {
  const LogEntry(
    this.level,
    this.tag,
    this.message, {
    required this.time,
    this.error,
    this.stackTrace,
  });

  final LogLevel level;
  final String tag;
  final String message;
  final DateTime time;
  final Object? error;
  final StackTrace? stackTrace;

  @override
  String toString() {
    final clock = time.toIso8601String().substring(11, 23);
    final reason = error == null ? '' : ' | $error';
    return '$clock ${level.name.toUpperCase()} [$tag] $message$reason';
  }
}

/// Writes down what the app is doing. Use it instead of `print`.
///
/// The last lines stay in memory, see [history], so a bug report can include
/// them. Never log a password, a token or anything personal.
abstract final class Log {
  /// Everything below this level is ignored.
  static LogLevel level = kReleaseMode ? LogLevel.info : LogLevel.debug;

  /// Receives every line, for example to send warnings to a crash service.
  static final List<void Function(LogEntry entry)> listeners = [];

  static const int _historySize = 300;
  static final Queue<LogEntry> _history = Queue();

  /// The most recent lines, oldest first.
  static List<LogEntry> get history => List.unmodifiable(_history);

  /// Details that only help while developing.
  static void d(String message, {String tag = 'app'}) =>
      _add(LogLevel.debug, tag, message);

  /// Something normal happened: started, saved, synced.
  static void i(String message, {String tag = 'app'}) =>
      _add(LogLevel.info, tag, message);

  /// Something went wrong, but the app can handle it.
  static void w(
    String message, {
    String tag = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) => _add(LogLevel.warning, tag, message, error, stackTrace);

  /// Something is broken. For an unexpected exception use
  /// `ErrorReporting.report`, which also logs it.
  static void e(
    String message, {
    String tag = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) => _add(LogLevel.error, tag, message, error, stackTrace);

  static void clear() => _history.clear();

  static void _add(
    LogLevel entryLevel,
    String tag,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (entryLevel.index < level.index) return;
    final entry = LogEntry(
      entryLevel,
      tag,
      message,
      time: clock.now(),
      error: error,
      stackTrace: stackTrace,
    );
    _history.add(entry);
    if (_history.length > _historySize) _history.removeFirst();
    for (final listener in listeners) {
      listener(entry);
    }
    if (!kReleaseMode) {
      developer.log(
        message,
        name: tag,
        level: const [500, 800, 900, 1000][entryLevel.index],
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
