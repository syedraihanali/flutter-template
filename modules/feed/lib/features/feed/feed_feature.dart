import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/feed_screen.dart';
import 'presentation/new_post_screen.dart';

final class FeedFeature extends AppFeature {
  const FeedFeature();

  @override
  String get name => 'feed';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.feed,
      label: (l10n) => l10n.feedTab,
      icon: Icons.dynamic_feed_outlined,
      selectedIcon: Icons.dynamic_feed_rounded,
      builder: (_, _) => const FeedScreen(),
    ),
  ];

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.newPost,
      (_) => const NewPostScreen(),
      transition: AppTransition.slideUp,
    ),
  ];
}
