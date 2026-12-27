import 'dart:developer';
import 'package:flutter/foundation.dart';

/// Every error that nothing else caught ends here. Called once in main().
void setUpErrorReporting() {
  final FlutterExceptionHandler? showInConsole = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    showInConsole?.call(details);
    reportError(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    reportError(error, stack);
    return true; // handled: the app keeps running
  };
}

/// The one place to send errors to a service such as Crashlytics:
/// `FirebaseCrashlytics.instance.recordError(error, stack);`
void reportError(Object error, StackTrace? stack) =>
    log("Uncaught error", error: error, stackTrace: stack);
