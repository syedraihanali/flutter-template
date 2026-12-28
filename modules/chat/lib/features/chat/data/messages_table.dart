import '../../../core/data.dart';

@DataClassName('ChatMessage')
@TableIndex(name: 'messages_of_chat', columns: {#chatId, #sentAt})
class Messages extends Table {
  TextColumn get id => text().clientDefault(Id.create)();
  TextColumn get chatId => text()();
  TextColumn get senderId => text()();
  TextColumn get body => text()();
  DateTimeColumn get sentAt => dateTime().clientDefault(utcNow)();

  /// When the user of this phone saw it. Own messages have it from the start.
  DateTimeColumn get readAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
