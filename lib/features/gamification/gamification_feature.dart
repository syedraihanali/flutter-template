import '../../app/routes.dart';
import '../../core/ui.dart';
import 'data/activity_repository.dart';
import 'presentation/progress_screen.dart';
import 'presentation/widget/celebration_layer.dart';
import 'presentation/widget/goal_setting.dart';
import 'presentation/widget/progress_card.dart';

/// Points, levels, streaks, achievements and a daily goal.
///
/// It listens to what the other features say with `eventsProvider` and gives
/// points for it. What counts how much is in `model/game_rules.dart`.
final class GamificationFeature extends AppFeature {
  const GamificationFeature();

  @override
  String get name => 'gamification';

  @override
  List<RouteBase> get routes => [
    appRoute(Routes.progress, (_) => const ProgressScreen()),
  ];

  @override
  List<Widget> get homeCards => const [ProgressCard()];

  @override
  List<Widget> get settings => const [GoalSetting()];

  @override
  Widget wrapApp(Widget child) => CelebrationLayer(child: child);

  @override
  Future<void> onStart(Ref ref) async {
    final activities = ref.read(activityRepositoryProvider);
    final events = ref.read(eventsProvider).stream.listen(activities.record);
    ref.onDispose(events.cancel);
  }
}
