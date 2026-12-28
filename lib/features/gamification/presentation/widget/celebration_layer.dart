import 'dart:async';

import '../../../../core/ui.dart';
import '../../controller/celebrations.dart';

/// Shows a new level, a reached goal or an achievement above every page.
class CelebrationLayer extends ConsumerWidget {
  const CelebrationLayer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(celebrationsProvider).firstOrNull;
    return Stack(
      children: [
        child,
        if (next != null)
          Positioned.fill(
            child: _Celebration(
              next,
              key: ObjectKey(next),
              onDone: ref.read(celebrationsProvider.notifier).next,
            ),
          ),
      ],
    );
  }
}

class _Celebration extends StatefulWidget {
  const _Celebration(this.celebration, {required this.onDone, super.key});

  final Celebration celebration;
  final VoidCallback onDone;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), () => widget.onDone());
    unawaited(Haptics.success());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final (icon, title, text) = switch (widget.celebration) {
      LevelReached(:final level) => (
        Icons.star_rounded,
        l10n.gamificationLevel(level),
        l10n.gamificationLevelUp,
      ),
      GoalReached() => (
        Icons.track_changes_rounded,
        l10n.gamificationGoalReached,
        l10n.gamificationGoalReachedText,
      ),
      AchievementReached(:final achievement) => (
        achievement.icon,
        achievement.title(l10n),
        l10n.gamificationNewAchievement,
      ),
    };
    return Stack(
      children: [
        const Positioned.fill(child: Confetti()),
        SafeArea(
          child: Align(
            alignment: const Alignment(0, -0.5),
            child: Padding(
              padding: EdgeInsets.all(24.r),
              child: Entrance(
                scale: 0.8,
                child: Semantics(
                  liveRegion: true,
                  child: Material(
                    color: colors.surface,
                    elevation: 8,
                    shadowColor: Colors.black38,
                    borderRadius: context.corners.sheet,
                    child: InkWell(
                      borderRadius: context.corners.sheet,
                      onTap: widget.onDone,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 28.w,
                          vertical: 24.h,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 56.sp, color: colors.warning),
                            const Gap(10),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: AppText.headline,
                            ),
                            const Gap(4),
                            Text(
                              text,
                              textAlign: TextAlign.center,
                              style: AppText.body.colored(colors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
