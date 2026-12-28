import '../../../../app/routes.dart';
import '../../../../core/ui.dart';
import '../../controller/game_controller.dart';

/// Level, streak and daily goal for the start page.
class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider).value;
    if (state == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final muted = context.colors.textMuted;
    return AppCard(
      onTap: () => context.push(Routes.progress),
      child: Row(
        children: [
          LevelRing(state, size: 64.r),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StreakText(state),
                const Gap(8),
                ProgressBar(
                  value: state.goalProgress,
                  color: context.colors.success,
                ),
                const Gap(6),
                Text(
                  l10n.gamificationGoalProgress(state.pointsToday, state.goal),
                  style: AppText.caption.colored(muted),
                ),
              ],
            ),
          ),
          const Gap(8),
          Icon(Icons.chevron_right_rounded, color: context.colors.textFaint),
        ],
      ),
    );
  }
}

/// The level inside of a ring that shows the way to the next one.
class LevelRing extends StatelessWidget {
  const LevelRing(this.state, {required this.size, super.key});

  final GameState state;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.gamificationLevel(state.level),
    excludeSemantics: true,
    child: ProgressRing(
      value: state.levelProgress,
      size: size,
      thickness: size * 0.1,
      child: Text(
        '${state.level}',
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class StreakText extends StatelessWidget {
  const StreakText(this.state, {super.key});

  final GameState state;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.local_fire_department_rounded,
        size: 20.sp,
        color: state.streak > 0
            ? context.colors.warning
            : context.colors.textFaint,
      ),
      const Gap(4),
      Flexible(
        child: Text(
          context.l10n.gamificationStreak(state.streak),
          style: AppText.label,
        ),
      ),
    ],
  );
}
