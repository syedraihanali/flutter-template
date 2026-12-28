import '../../../../app/routes.dart';
import '../../../../core/ui.dart';
import '../../controller/tasks_controller.dart';
import 'task_tile.dart';

/// What is due today, for the start page.
class DueTodayCard extends ConsumerWidget {
  const DueTodayCard({super.key});

  static const int _max = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tasks = ref.watch(dueTodayProvider).value ?? const [];
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: SectionTitle(
              l10n.tasksToday,
              onAction: () => context.go(Routes.tasks),
            ),
          ),
          if (tasks.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(6.w, 4.h, 6.w, 10.h),
              child: Text(
                l10n.tasksTodayDone,
                style: AppText.body.colored(context.colors.textMuted),
              ),
            ),
          for (final task in tasks.take(_max))
            TaskTile(task, canDelete: false, key: ValueKey(task.id)),
          AppButton(
            label: l10n.tasksNew,
            icon: Icons.add_rounded,
            style: AppButtonStyle.text,
            onPressed: () => context.push(Routes.newTask).ignore(),
          ),
        ],
      ),
    );
  }
}
