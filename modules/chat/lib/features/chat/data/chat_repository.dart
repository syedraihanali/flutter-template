import '../../../core/data.dart';
import 'chat_repository.drift.dart';
import 'messages_table.dart';
import 'messages_table.drift.dart';

export 'messages_table.drift.dart' show ChatMessage;

/// The messages on this device.
@DriftAccessor(tables: [Messages])
class ChatRepository extends DatabaseAccessor<GeneratedDatabase>
    with $ChatRepositoryMixin {
  ChatRepository(super.attachedDatabase, this._outbox);

  static const String collection = 'messages';

  final Outbox _outbox;

  /// The newest [count] messages of a chat, the newest first.
  Stream<List<ChatMessage>> watchChat(String chatId, {int count = 50}) =>
      (select(messages)
            ..where((m) => m.chatId.equals(chatId))
            ..orderBy([(m) => OrderingTerm.desc(m.sentAt)])
            ..limit(count))
          .watch();

  /// The last message of every chat, by the id of the chat.
  Stream<Map<String, ChatMessage>> watchLast() {
    final newer = alias(messages, 'newer');
    final query = select(messages)
      ..where(
        (m) => notExistsQuery(
          select(newer)..where(
            (n) =>
                n.chatId.equalsExp(m.chatId) &
                n.sentAt.isBiggerThan(m.sentAt),
          ),
        ),
      );
    return query.watch().map((rows) => {for (final m in rows) m.chatId: m});
  }

  /// How many messages were not read, by the id of the chat.
  Stream<Map<String, int>> watchUnread() {
    final count = messages.id.count();
    final query = selectOnly(messages)
      ..addColumns([messages.chatId, count])
      ..where(messages.readAt.isNull())
      ..groupBy([messages.chatId]);
    return query.watch().map(
      (rows) => {
        for (final row in rows) row.read(messages.chatId)!: row.read(count)!,
      },
    );
  }

  /// Saves the message at once. It is sent as soon as there is a connection.
  Future<ChatMessage> send(String chatId, String text, {required String me}) =>
      transaction(() async {
        final message = ChatMessage(
          id: Id.create(),
          chatId: chatId,
          senderId: me,
          body: text,
          sentAt: utcNow(),
          readAt: utcNow(),
        );
        await into(messages).insert(message);
        await _outbox.add(
          collection,
          message.id,
          OutboxAction.create,
          toJson(message),
        );
        return message;
      });

  Future<void> markRead(String chatId) => transaction(() async {
    final unread =
        await (select(messages)..where(
              (m) => m.chatId.equals(chatId) & m.readAt.isNull(),
            ))
            .get();
    final now = utcNow();
    for (final message in unread) {
      await (update(messages)..where((m) => m.id.equals(message.id))).write(
        MessagesCompanion(readAt: Value(now)),
      );
      await _outbox.add(collection, message.id, OutboxAction.update, {
        'read_at': now.toIso8601String(),
      });
    }
  });

  /// The same message may arrive live and again with the next sync.
  Future<void> store(List<Json> records) => batch(
    (batch) => batch.insertAllOnConflictUpdate(
      messages,
      records.map(fromJson).toList(),
    ),
  );

  Future<void> removeAll(List<String> ids) =>
      (delete(messages)..where((m) => m.id.isIn(ids))).go();

  static Json toJson(ChatMessage message) => {
    'chat_id': message.chatId,
    'sender_id': message.senderId,
    'text': message.body,
    'sent_at': message.sentAt.toUtc().toIso8601String(),
  };

  static ChatMessage fromJson(Json json) => ChatMessage(
    id: json.requireString('id'),
    chatId: json.requireString('chat_id'),
    senderId: json.getString('sender_id'),
    body: json.getString('text'),
    sentAt: json.getDate('sent_at', or: utcNow()),
    readAt: json.getDateOrNull('read_at'),
  );
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) =>
      ChatRepository(ref.watch(databaseProvider), ref.watch(outboxProvider)),
);
