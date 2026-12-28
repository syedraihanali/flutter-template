import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/chat_controller.dart';

class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastMessagesProvider).value ?? const {};
    final unread = ref.watch(unreadByChatProvider).value ?? const {};
    final controller = ref.read(chatsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatTab)),
      body: AsyncView(
        value: ref.watch(chatsProvider),
        loading: const SkeletonList(),
        onRetry: controller.refresh,
        isEmpty: (chats) => chats.isEmpty,
        empty: EmptyView(
          icon: Icons.forum_outlined,
          title: l10n.chatEmpty,
          text: l10n.chatEmptyText,
        ),
        builder: (chats) {
          // The newest conversation is at the top.
          final sorted = chats.sorted((a, b) {
            final timeA = last[a.id]?.sentAt, timeB = last[b.id]?.sentAt;
            if (timeA == null || timeB == null) {
              return (timeB == null ? 0 : 1) - (timeA == null ? 0 : 1);
            }
            return timeB.compareTo(timeA);
          });
          return PullToRefresh(
            onRefresh: controller.refresh,
            child: ListView.builder(
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                final chat = sorted[index];
                final message = last[chat.id];
                final count = unread[chat.id] ?? 0;
                return ListTile(
                  leading: AppAvatar(name: chat.name, image: chat.image),
                  title: Text(chat.name, style: AppText.label),
                  subtitle: message == null
                      ? null
                      : Text(
                          message.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (message != null)
                        Text(
                          message.sentAt.agoText(l10n),
                          style: AppText.caption.colored(
                            context.colors.textMuted,
                          ),
                        ),
                      if (count > 0) ...[const Gap(4), AppBadge('$count')],
                    ],
                  ),
                  onTap: () => context.push(Routes.chat(chat.id)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
