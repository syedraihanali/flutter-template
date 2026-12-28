import 'dart:async';

import 'package:flutter/foundation.dart';

import '../logging/log.dart';
import 'failure.dart';

/// A service that collects crashes, such as Crashlytics or Sentry.
///
/// Connect one by setting [ErrorReporting.reporter] in a startup step.
abstract interface class CrashReporter {
  FutureOr<void> record(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool isFatal,
  });

  /// Which user had the problem. Pass an id, never a name or an email address.
  FutureOr<void> setUser(String? id);
}

/// The one place where unexpected errors arrive.
abstract final class ErrorReporting {
  /// Null means errors are only written to the log.
  static CrashReporter? reporter;

  /// Catches every error that nobody else caught. Runs first in `bootstrap`.
  static void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      report(
        details.exception,
        details.stack,
        reason: details.context?.toDescription(),
        isFatal: true,
      );
    };
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      report(error, stackTrace, isFatal: true);
      return true;
    };
  }

  /// Reports an error that was caught, but should not have happened.
  ///
  /// Normal problems, such as no internet or a wrong password, are only
  /// logged. They would hide the real ones.
  static void report(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool isFatal = false,
  }) {
    if (error is Failure && !error.isUnexpected) {
      Log.w(reason ?? 'Failed', tag: 'error', error: error);
      return;
    }
    Log.e(
      reason ?? 'Unexpected error',
      tag: 'error',
      error: error,
      stackTrace: stackTrace,
    );
    try {
      unawaited(
        Future.value(
          reporter?.record(error, stackTrace, reason: reason, isFatal: isFatal),
        ).catchError(_ignore),
      );
    } catch (error) {
      _ignore(error);
    }
  }

  // A problem in the crash service must never cause the next crash.
  static void _ignore(Object error) =>
      Log.w('Crash was not reported', tag: 'error', error: error);
}
