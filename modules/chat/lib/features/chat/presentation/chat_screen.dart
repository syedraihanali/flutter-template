import 'dart:async';

import '../../../core/ui.dart';
import '../controller/chat_controller.dart';
import '../data/chat_repository.dart';
import 'widget/message_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _text = TextEditingController();

  ChatController get _controller => ref.read(chatProvider(widget.id).notifier);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    await ref.read(messengerProvider).attempt(() => _controller.send(text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chat = ref
        .watch(chatsProvider)
        .value
        ?.firstWhereOrNull((chat) => chat.id == widget.id);
    final isTyping = ref.watch(chatProvider(widget.id));
    // Everything that is visible here counts as read.
    ref.listen(
      chatMessagesProvider(widget.id),
      (_, _) => unawaited(_controller.markRead()),
    );
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAvatar(name: chat?.name ?? '', image: chat?.image, size: 32),
            const Gap(10),
            Flexible(
              child: Text(chat?.name ?? '', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: PageWidth(
        child: Column(
          children: [
            Expanded(
              child: AsyncView(
                value: ref.watch(chatMessagesProvider(widget.id)),
                isEmpty: (messages) => messages.isEmpty,
                empty: EmptyView(
                  icon: Icons.waving_hand_outlined,
                  title: l10n.chatNoMessages,
                ),
                builder: _Messages.new,
              ),
            ),
            if (isTyping)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                child: Row(
                  children: [
                    Text(
                      '${chat?.name ?? ''} ${l10n.chatTyping}'.trim(),
                      style: AppText.caption.colored(context.colors.textMuted),
                    ),
                    const Gap(6),
                    const TypingDots(size: 5),
                  ],
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12.w, 6.h, 6.w, 8.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _text,
                        hint: l10n.chatWrite,
                        capitalization: TextCapitalization.sentences,
                        minLines: 1,
                        maxLines: 5,
                        onChanged: (_) => _controller.tellTyping(),
                      ),
                    ),
                    const Gap(4),
                    IconButton(
                      tooltip: l10n.chatSend,
                      onPressed: _send,
                      color: context.colors.primary,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Messages extends ConsumerWidget {
  const _Messages(this.messages);

  /// The newest first.
  final List<ChatMessage> messages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(myIdProvider);
    final waiting = ref.watch(waitingMessagesProvider).value ?? const {};
    return ListView.builder(
      reverse: true,
      padding: EdgeInsets.all(12.w),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final before = index + 1 < messages.length ? messages[index + 1] : null;
        final day = message.sentAt.toLocal();
        final isNewDay =
            before == null || !before.sentAt.toLocal().isSameDay(day);
        return Column(
          key: ValueKey(message.id),
          children: [
            if (isNewDay)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Text(
                  message.sentAt.friendlyDay(context.l10n),
                  style: AppText.caption.colored(context.colors.textMuted),
                ),
              ),
            MessageBubble(
              message,
              isMine: message.senderId == me,
              isWaiting: waiting.contains(message.id),
            ),
          ],
        );
      },
    );
  }
}
