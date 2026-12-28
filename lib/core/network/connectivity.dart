import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/log.dart';

/// Whether the device has a network connection.
///
/// True means a connection exists, not that the server answers. So use it to
/// show a hint and to start a sync, never to block a request.
final onlineProvider = NotifierProvider<OnlineController, bool>(
  OnlineController.new,
);

class OnlineController extends Notifier<bool> {
  @override
  bool build() {
    final subscription = ref
        .watch(connectionChangesProvider)
        .listen(
          (isOnline) => state = isOnline,
          // Not supported here: assume there is a connection.
          onError: (Object error) =>
              Log.w('Connection is unknown', tag: 'network', error: error),
        );
    ref.onDispose(subscription.cancel);
    return true;
  }
}

/// What the system says about the connection. Replace it in tests.
final connectionChangesProvider = Provider<Stream<bool>>((ref) => _changes());

Stream<bool> _changes() async* {
  final connectivity = Connectivity();
  yield _isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_isOnline);
}

bool _isOnline(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);
