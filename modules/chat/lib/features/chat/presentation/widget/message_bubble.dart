import '../../../../core/ui.dart';
import '../../data/chat_repository.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble(
    this.message, {
    required this.isMine,
    required this.isWaiting,
    super.key,
  });

  final ChatMessage message;
  final bool isMine;

  /// Not on the server yet.
  final bool isWaiting;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isMine ? colors.onPrimary : colors.text;
    final corner = context.corners.card.topLeft;
    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(maxWidth: 280.w),
        margin: EdgeInsets.symmetric(vertical: 3.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isMine ? colors.primary : colors.surfaceMuted,
          borderRadius: BorderRadiusDirectional.only(
            topStart: corner,
            topEnd: corner,
            bottomStart: isMine ? corner : Radius.zero,
            bottomEnd: isMine ? Radius.zero : corner,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(message.body, style: AppText.body.colored(color)),
            const Gap(2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.sentAt.timeText(context.l10n),
                  style: AppText.size(
                    10,
                  ).colored(color.withValues(alpha: 0.8)),
                ),
                if (isMine) ...[
                  const Gap(4),
                  Icon(
                    isWaiting ? Icons.schedule_rounded : Icons.done_rounded,
                    size: 12.sp,
                    color: color.withValues(alpha: 0.8),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
