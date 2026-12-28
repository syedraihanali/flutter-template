import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/feed_controller.dart';
import 'widget/post_card.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(feedProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedTab)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.feedNew,
        onPressed: () => context.push(Routes.newPost),
        child: const Icon(Icons.edit_rounded),
      ),
      body: PageWidth(
        child: PagedListView(
          value: ref.watch(feedProvider),
          onRefresh: controller.refresh,
          onLoadMore: controller.loadMore,
          empty: EmptyView(
            icon: Icons.dynamic_feed_outlined,
            title: l10n.feedEmpty,
            text: l10n.feedEmptyText,
          ),
          itemBuilder: (context, post) =>
              PostCard(post, key: ValueKey(post.id)),
        ),
      ),
    );
  }
}
