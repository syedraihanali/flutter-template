import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../../../core/core.dart';

/// Sends errors to Crashlytics, together with the last warnings of the log.
final class CrashlyticsReporter implements CrashReporter {
  CrashlyticsReporter(this._crashlytics) {
    Log.listeners.add((entry) {
      if (entry.level.index >= LogLevel.warning.index) {
        _crashlytics.log('$entry').ignore();
      }
    });
  }

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> record(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool isFatal = false,
  }) => _crashlytics.recordError(
    error,
    stackTrace,
    reason: reason,
    fatal: isFatal,
  );

  @override
  Future<void> setUser(String? id) => _crashlytics.setUserIdentifier(id ?? '');
}
