import '../../../../app/routes.dart';
import '../../../../core/ui.dart';
import '../../controller/tasks_controller.dart';
import '../../data/tasks_repository.dart';
import '../../model/task_priority.dart';

/// One task: check it, open it, or swipe it away.
class TaskTile extends ConsumerWidget {
  const TaskTile(
    this.task, {
    this.isWaiting = false,
    this.canDelete = true,
    super.key,
  });

  final Task task;

  /// Whether it has changes that are not on the server yet.
  final bool isWaiting;
  final bool canDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tile = InkWell(
      onTap: () => context.push(Routes.task(task.id)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
        child: Row(
          children: [
            Checkbox(
              value: task.doneAt != null,
              shape: const CircleBorder(),
              semanticLabel: task.title,
              onChanged: (isDone) => _setDone(ref, isDone: isDone!),
            ),
            Expanded(child: _Texts(task)),
            if (isWaiting)
              Tooltip(
                message: context.l10n.tasksNotSent,
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: 18.sp,
                  color: context.colors.textFaint,
                ),
              ),
            const Gap(10),
          ],
        ),
      ),
    );
    if (!canDelete) return tile;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: context.colors.soft(context.colors.danger),
        alignment: AlignmentDirectional.centerEnd,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Icon(Icons.delete_outline, color: context.colors.danger),
      ),
      onDismissed: (_) => deleteTask(ref, task),
      child: tile,
    );
  }

  Future<void> _setDone(WidgetRef ref, {required bool isDone}) {
    Haptics.tap();
    final actions = ref.read(taskActionsProvider);
    return ref
        .read(messengerProvider)
        .attempt(() => actions.setDone(task, isDone: isDone));
  }
}

/// Deletes the task and offers to bring it back.
Future<void> deleteTask(WidgetRef ref, Task task) async {
  final messenger = ref.read(messengerProvider);
  final actions = ref.read(taskActionsProvider);
  final text = ref.context.l10n.tasksDeleted;
  if (await messenger.attempt(() => actions.remove(task))) {
    messenger.undo(text, () => messenger.attempt(() => actions.restore(task)));
  }
}

class _Texts extends StatelessWidget {
  const _Texts(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDone = task.doneAt != null;
    final due = task.dueAt?.toLocal();
    final isLate = !isDone && due != null && due.isBefore(clock.now());
    final color = isLate ? colors.danger : colors.textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (task.priority == TaskPriority.high && !isDone) ...[
              Icon(
                Icons.flag_rounded,
                size: 16.sp,
                color: colors.danger,
                semanticLabel: context.l10n.tasksPriorityHigh,
              ),
              const Gap(4),
            ],
            Expanded(
              child: Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: isDone
                    ? AppText.body.crossedOut.colored(colors.textFaint)
                    : AppText.body.w500,
              ),
            ),
          ],
        ),
        if (due != null && !isDone)
          Row(
            children: [
              Flexible(
                child: Text(
                  due.friendlyText(context.l10n),
                  style: AppText.caption.colored(color),
                ),
              ),
              if (task.hasReminder) ...[
                const Gap(6),
                Icon(Icons.notifications_none, size: 14.sp, color: color),
              ],
              if (task.repeat != NotificationRepeat.never) ...[
                const Gap(4),
                Icon(Icons.repeat_rounded, size: 14.sp, color: color),
              ],
            ],
          ),
      ],
    );
  }
}
