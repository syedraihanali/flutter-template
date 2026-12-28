import 'package:intl/intl.dart';

import '../../../core/ui.dart';
import '../controller/game_controller.dart';
import '../model/game_rules.dart';
import 'widget/progress_card.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.gamificationTitle)),
    body: AsyncView(value: ref.watch(gameProvider), builder: _Content.new),
  );
}

class _Content extends StatelessWidget {
  const _Content(this.state);

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return PageWidth(
      child: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          const Gap(8),
          Center(child: LevelRing(state, size: 132.r)),
          const Gap(12),
          Center(
            child: CountUp(
              value: state.points,
              from: 0,
              format: (points) => l10n.gamificationPoints(points.round()),
              style: AppText.headline,
            ),
          ),
          const Gap(2),
          Center(
            child: Text(
              l10n.gamificationToNext(state.pointsToNextLevel),
              style: AppText.body.colored(colors.textMuted),
            ),
          ),
          const Gap(24),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: StreakText(state)),
                    Text(
                      l10n.gamificationBest(state.bestStreak),
                      style: AppText.caption.colored(colors.textMuted),
                    ),
                  ],
                ),
                const Gap(14),
                _Week(state.week),
              ],
            ),
          ),
          const Gap(14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.gamificationGoal, style: AppText.label),
                const Gap(10),
                ProgressBar(value: state.goalProgress, color: colors.success),
                const Gap(8),
                Text(
                  l10n.gamificationGoalProgress(state.pointsToday, state.goal),
                  style: AppText.caption.colored(colors.textMuted),
                ),
              ],
            ),
          ),
          const Gap(24),
          SectionTitle(l10n.gamificationAchievements),
          const Gap(10),
          for (final achievement in GameRules.achievements) ...[
            _AchievementTile(achievement, state),
            const Gap(10),
          ],
        ],
      ),
    );
  }
}

/// One circle for each day of the week.
class _Week extends StatelessWidget {
  const _Week(this.days);

  final List<bool> days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // 1 January 2024 was a Monday.
    final monday = DateTime(2024);
    final name = DateFormat.E(context.l10n.localeName);
    return Row(
      children: [
        for (final (index, isActive) in days.indexed)
          Expanded(
            child: Column(
              children: [
                Container(
                  width: 32.r,
                  height: 32.r,
                  decoration: BoxDecoration(
                    color: isActive ? colors.primary : colors.surfaceMuted,
                    shape: BoxShape.circle,
                  ),
                  child: isActive
                      ? Icon(
                          Icons.check_rounded,
                          size: 18.sp,
                          color: colors.onPrimary,
                        )
                      : null,
                ),
                const Gap(4),
                Text(
                  name.format(monday.plusDays(index)),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: AppText.size(11).colored(colors.textMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile(this.achievement, this.state);

  final Achievement achievement;
  final GameState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isReached = achievement.isReached(state);
    return AppCard(
      padding: EdgeInsets.all(12.r),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: isReached
                  ? colors.soft(colors.warning)
                  : colors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              achievement.icon,
              size: 24.sp,
              color: isReached ? colors.warning : colors.textFaint,
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(achievement.title(l10n), style: AppText.label),
                Text(
                  achievement.text(l10n),
                  style: AppText.caption.colored(colors.textMuted),
                ),
                if (!isReached) ...[
                  const Gap(8),
                  ProgressBar(value: achievement.progress(state), height: 5),
                ],
              ],
            ),
          ),
          if (isReached) ...[
            const Gap(8),
            Icon(Icons.check_circle_rounded, color: colors.success),
          ],
        ],
      ),
    );
  }
}
