import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/io.dart';

/// One open connection. `LiveController` makes a new one after every break.
abstract interface class SocketConnection {
  Stream<String> get messages;
  void send(String message);
  Future<void> close();
}

typedef SocketConnector = Future<SocketConnection> Function(
  Uri address,
  Map<String, String> headers,
);

/// Opens the connection. Replace it in tests, or for a service with its own
/// package, such as Pusher or Socket.IO.
final socketConnectorProvider = Provider<SocketConnector>(
  (ref) => (address, headers) async {
    final channel = IOWebSocketChannel.connect(
      address,
      headers: headers,
      connectTimeout: const Duration(seconds: 15),
    );
    await channel.ready;
    return _WebSocket(channel);
  },
);

final class _WebSocket implements SocketConnection {
  _WebSocket(this._channel);

  final IOWebSocketChannel _channel;

  @override
  Stream<String> get messages =>
      _channel.stream.where((message) => message is String).cast();

  @override
  void send(String message) => _channel.sink.add(message);

  @override
  Future<void> close() => _channel.sink.close();
}
