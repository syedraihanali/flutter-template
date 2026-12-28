import 'dart:async';

import '../../../core/core.dart';
import '../../../core/data.dart' show outboxProvider;
import '../data/chat_repository.dart';

@immutable
final class Chat {
  const Chat({required this.id, required this.name, this.image});

  factory Chat.fromJson(Json json) => Chat(
    id: json.requireString('id'),
    name: json.getString('name'),
    image: json.getStringOrNull('image'),
  );

  final String id;
  final String name;
  final String? image;
}

/// The conversations. The list of the last time is shown without internet.
final chatsProvider = AsyncNotifierProvider<ChatsController, List<Chat>>(
  ChatsController.new,
);

class ChatsController extends CachedNotifier<List<Chat>> {
  @override
  String get cacheKey => 'chats';

  @override
  Future<Json> download() => ref.read(apiClientProvider).get('/chats');

  @override
  List<Chat> parse(Json json) => json.getList('data', Chat.fromJson);
}

final lastMessagesProvider = StreamProvider<Map<String, ChatMessage>>(
  (ref) => ref.watch(chatRepositoryProvider).watchLast(),
);

final unreadByChatProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(chatRepositoryProvider).watchUnread(),
);

/// The number on the tab.
final Provider<int> unreadMessagesProvider = Provider(
  (ref) => ref.watch(unreadByChatProvider).value?.values.sum ?? 0,
);

/// Who the user of this phone is.
final myIdProvider = Provider<String>(
  (ref) => ref.watch(sessionProvider).userId ?? 'me',
);

/// The messages of one chat, the newest first.
final chatMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, String>(
      (ref, chatId) => ref.watch(chatRepositoryProvider).watchChat(chatId),
    );

/// Messages that are not on the server yet.
final waitingMessagesProvider = StreamProvider.autoDispose<Set<String>>(
  (ref) => ref
      .watch(outboxProvider)
      .watchWaitingIds(ChatRepository.collection),
);

/// An open chat: receives live messages and tells whether somebody is typing.
final chatProvider = NotifierProvider.autoDispose
    .family<ChatController, bool, String>(ChatController.new);

class ChatController extends Notifier<bool> {
  ChatController(this.chatId);

  final String chatId;

  static const Duration _typingTime = Duration(seconds: 4);

  final Throttler _typing = Throttler(const Duration(seconds: 3));
  Timer? _typingEnds;

  String get _channel => 'chat-$chatId';
  ChatRepository get _repository => ref.read(chatRepositoryProvider);

  /// True while the other side is typing.
  @override
  bool build() {
    final live = ref.watch(liveProvider.notifier);
    final messages = live.channel(_channel).listen(_receive);
    ref
      ..onDispose(messages.cancel)
      ..onDispose(() => _typingEnds?.cancel())
      // Nothing arrives live while there is no connection, so catch up.
      ..listen(liveProvider, (_, state) {
        if (state == LiveState.on) {
          unawaited(ref.read(syncProvider.notifier).sync());
        }
      });
    return false;
  }

  Future<void> _receive(LiveMessage message) async {
    switch (message.event) {
      case 'typing':
        if (message.data.getString('user') == ref.read(myIdProvider)) return;
        state = true;
        _typingEnds?.cancel();
        _typingEnds = Timer(_typingTime, () => state = false);
      case 'message':
        await _repository.store([message.data]);
        if (ref.mounted) state = false;
    }
  }

  Future<void> send(String text) async {
    await _repository.send(chatId, text, me: ref.read(myIdProvider));
    _typing.reset();
    ref.read(eventsProvider).emit('message_sent');
  }

  /// Call it for every letter, it only tells the others now and then.
  void tellTyping() => _typing.run(
    () => ref
        .read(liveProvider.notifier)
        .send(
          'typing',
          channel: _channel,
          data: {'user': ref.read(myIdProvider)},
        ),
  );

  Future<void> markRead() => _repository.markRead(chatId);
}
