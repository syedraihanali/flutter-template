import '../../../core/data.dart';
import 'chat_repository.dart';

final class ChatSync extends RestSyncHandler {
  ChatSync(super.api, super.outbox, this._chats);

  final ChatRepository _chats;

  @override
  String get collection => ChatRepository.collection;

  @override
  String get path => '/messages';

  @override
  Future<void> store(List<Json> records) => _chats.store(records);

  @override
  Future<void> removeAll(List<String> ids) => _chats.removeAll(ids);
}
