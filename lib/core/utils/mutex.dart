/// Runs async jobs one after the other, in the order they were added.
///
/// Use it when two jobs at the same time would break something, such as
/// writing the login while a logout is deleting it.
final class Mutex {
  Future<void> _last = Future.value();

  /// Runs [job] when all earlier jobs are done. An error of an earlier job does
  /// not stop later ones.
  Future<T> run<T>(Future<T> Function() job) {
    final result = _last.then((_) => job());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }
}

/// Lets only one run of a job happen at a time. Everyone who asks while it runs
/// gets the result of that run.
final class SingleFlight<T> {
  Future<T>? _running;

  bool get isRunning => _running != null;

  Future<T> run(Future<T> Function() job) =>
      _running ??= job().whenComplete(() => _running = null);
}
