import '../../app/routes.dart';
import '../../core/data.dart' show SyncHandler, outboxProvider;
import '../../core/ui.dart';
import 'controller/chat_controller.dart';
import 'data/chat_repository.dart';
import 'data/chat_sync.dart';
import 'presentation/chat_screen.dart';
import 'presentation/chats_screen.dart';

final class ChatFeature extends AppFeature {
  const ChatFeature();

  @override
  String get name => 'chat';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.chats,
      label: (l10n) => l10n.chatTab,
      icon: Icons.chat_bubble_outline_rounded,
      selectedIcon: Icons.chat_bubble_rounded,
      badge: unreadMessagesProvider,
      builder: (_, _) => const ChatsScreen(),
    ),
  ];

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.chat(':id'),
      (state) => ChatScreen(id: state.pathParameters['id']!),
    ),
  ];

  @override
  List<SyncHandler> syncHandlers(Ref ref) => [
    ChatSync(
      ref.watch(apiClientProvider),
      ref.watch(outboxProvider),
      ref.watch(chatRepositoryProvider),
    ),
  ];
}
