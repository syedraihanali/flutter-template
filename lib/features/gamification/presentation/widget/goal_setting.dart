import '../../../../core/ui.dart';
import '../../controller/game_controller.dart';
import '../../model/game_rules.dart';

/// The daily goal on the settings page.
class GoalSetting extends ConsumerWidget {
  const GoalSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final goal = ref.watch(dailyGoalProvider);
    return SettingsGroup(
      title: l10n.gamificationTitle,
      children: [
        SettingsTile(
          icon: Icons.track_changes_rounded,
          title: l10n.gamificationGoal,
          value: l10n.gamificationPoints(goal),
          onTap: () async {
            final controller = ref.read(dailyGoalProvider.notifier);
            final chosen = await showOptions(
              context,
              title: l10n.gamificationGoal,
              selected: goal,
              options: [
                for (final points in GameRules.goals)
                  SheetOption(points, l10n.gamificationPoints(points)),
              ],
            );
            if (chosen != null) await controller.set(chosen);
          },
        ),
      ],
    );
  }
}
