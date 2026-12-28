# Live data

For things that arrive the moment they happen: chat, live tracking, prices, "is typing". The address is `SOCKET_URL` in `config/*.json`, such as `wss://api.example.com/live`.

```dart
final priceProvider = StreamProvider.autoDispose.family<double, String>(
  (ref, id) => ref
      .watch(liveProvider.notifier)
      .channel('product-$id')
      .where((message) => message.event == 'price')
      .map((message) => message.data.getDouble('value')),
);
```

The connection opens with the first listener and closes with the last. After a break it comes back by itself and joins all channels again. In the background it is closed, use push messages there.

`send('typing', channel: 'chat-7')` sends something that may get lost. Everything that must arrive goes through the [outbox](sync.md).

## Never miss anything

Nothing arrives while there is no connection. So load the current state when it is back:

```dart
ref.listen(liveProvider, (_, state) {
  if (state == LiveState.on) refresh();
});
```

`ChatController` and `TrackingController` in the modules do this.

## What the server speaks

Text messages with JSON:

| From the app | Meaning |
|---|---|
| `{"event":"join","channel":"chat-7","data":{}}` | wants messages of this channel. Check whether this user may |
| `{"event":"leave","channel":"chat-7","data":{}}` | does not want them anymore |
| `{"event":"ping","data":{}}` | answer with `{"event":"pong"}` within 10 seconds |
| `{"event":"typing","channel":"chat-7","data":{...}}` | pass it on to the others in the channel |

From the server: `{"event":"message","channel":"chat-7","data":{...}}`.

The login token is in the header `Authorization` when the connection opens.

## Socket.IO, Pusher, Ably

Replace only the connection. Everything above it stays:

```dart
// in AppFeature.overrides
socketConnectorProvider.overrideWithValue(
  (address, headers) async => MySocketIoConnection(address, headers),
)
```

`SocketConnection` has three members: `messages`, `send` and `close`. For Socket.IO emit the text as one event, and on the server read `event` and `channel` from it.
