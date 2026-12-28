import '../../../../core/ui.dart';
import '../../controller/feed_controller.dart';
import '../../model/post.dart';

enum _MenuItem { report, hidePerson }

class PostCard extends ConsumerWidget {
  const PostCard(this.post, {super.key});

  final Post post;

  Future<void> _showMenu(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = ref.read(feedProvider.notifier);
    final messenger = ref.read(messengerProvider);
    final item = await showOptions(
      context,
      options: [
        SheetOption(
          _MenuItem.report,
          l10n.feedReport,
          icon: Icons.flag_outlined,
        ),
        SheetOption(
          _MenuItem.hidePerson,
          l10n.feedHidePerson,
          icon: Icons.person_off_outlined,
          isDangerous: true,
        ),
      ],
    );
    if (item == null) return;
    await messenger.attempt(
      () => switch (item) {
        _MenuItem.report => controller.report(post),
        _MenuItem.hidePerson => controller.hidePerson(post.authorId),
      },
      success: switch (item) {
        _MenuItem.report => l10n.feedReported,
        _MenuItem.hidePerson => l10n.feedPersonHidden,
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(name: post.authorName, image: post.authorImage),
              const Gap(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorName, style: AppText.label),
                    Text(
                      post.createdAt.agoText(l10n),
                      style: AppText.caption.colored(colors.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.more,
                onPressed: () => _showMenu(context, ref),
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
          if (post.text.isNotEmpty) ...[
            const Gap(10),
            Text(post.text, style: AppText.body),
          ],
          if (post.image case final image?) ...[
            const Gap(10),
            AspectRatio(
              aspectRatio: 4 / 3,
              child: AppImage(
                image,
                width: double.infinity,
                borderRadius: context.corners.small,
              ),
            ),
          ],
          const Gap(6),
          _LikeButton(post),
        ],
      ),
    );
  }
}

class _LikeButton extends ConsumerWidget {
  const _LikeButton(this.post);

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLiked = post.isLiked;
    final color = isLiked ? context.colors.danger : context.colors.textMuted;
    return Semantics(
      button: true,
      toggled: isLiked,
      label: '${context.l10n.feedLike}, ${post.likes}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: context.corners.small,
        onTap: () {
          Haptics.tick();
          ref
              .read(messengerProvider)
              .attempt(
                () => ref
                    .read(feedProvider.notifier)
                    .setLiked(post, isLiked: !isLiked),
              );
        },
        child: Padding(
          padding: EdgeInsets.all(8.r),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: Motion.fast,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(isLiked),
                  size: 22.sp,
                  color: color,
                ),
              ),
              const Gap(6),
              Text(
                post.likes.compact(context.l10n.localeName),
                style: AppText.label.steadyDigits.colored(color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
