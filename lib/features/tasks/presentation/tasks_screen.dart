import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/tasks_controller.dart';
import '../data/tasks_repository.dart';
import 'widget/task_tile.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(taskFilterProvider);
    final controller = ref.read(taskFilterProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tasksTab)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.tasksNew,
        onPressed: () => context.push(Routes.newTask),
        child: const Icon(Icons.add_rounded),
      ),
      body: PageWidth(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: AppSearchField(onSearch: controller.search),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.tasksOpen)),
                  ButtonSegment(value: true, label: Text(l10n.tasksDone)),
                ],
                selected: {filter.isDone},
                showSelectedIcon: false,
                expandedInsets: EdgeInsets.zero,
                onSelectionChanged: (value) =>
                    controller.showDone(isDone: value.single),
              ),
            ),
            Expanded(
              child: AsyncView(
                value: ref.watch(tasksProvider),
                loading: const SkeletonList(),
                onRetry: () => ref.invalidate(tasksProvider),
                isEmpty: (tasks) => tasks.isEmpty,
                empty: _Empty(filter),
                builder: _TaskList.new,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.filter);

  final TaskFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (filter.search.isNotEmpty) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: l10n.tasksNotFound,
      );
    }
    if (filter.isDone) {
      return EmptyView(
        icon: Icons.task_alt_rounded,
        title: l10n.tasksEmptyDone,
      );
    }
    return EmptyView(
      icon: Icons.checklist_rounded,
      title: l10n.tasksEmptyTitle,
      text: l10n.tasksEmptyText,
      actionLabel: l10n.tasksNew,
      onAction: () => context.push(Routes.newTask).ignore(),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList(this.tasks);

  final List<Task> tasks;

  /// Titles and tasks in one flat list, so only what is visible is built.
  List<Object> _rows(AppLocalizations l10n, DateTime today) {
    String groupOf(Task task) {
      if (task.doneAt != null) return l10n.tasksDone;
      final due = task.dueAt?.toLocal();
      if (due == null) return l10n.tasksSomeday;
      return switch (due.daysFrom(today)) {
        < 0 => l10n.tasksOverdue,
        0 => l10n.today,
        _ => l10n.tasksUpcoming,
      };
    }

    final groups = tasks.groupListsBy(groupOf);
    if (groups.length == 1) return tasks;
    return [
      for (final MapEntry(:key, :value) in groups.entries) ...[key, ...value],
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = _rows(context.l10n, ref.watch(todayProvider));
    final waiting = ref.watch(waitingTaskIdsProvider).value ?? const {};
    return PullToRefresh(
      onRefresh: () => ref.read(syncProvider.notifier).sync(),
      child: ListView.builder(
        // Room for the button at the bottom.
        padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 96.h),
        itemCount: rows.length,
        itemBuilder: (context, index) => switch (rows[index]) {
          final Task task => TaskTile(
            task,
            isWaiting: waiting.contains(task.id),
            key: ValueKey(task.id),
          ),
          final title => Padding(
            padding: EdgeInsets.fromLTRB(8.w, 16.h, 8.w, 6.h),
            child: Semantics(
              header: true,
              child: Text(
                '$title',
                style: AppText.label.colored(context.colors.textMuted),
              ),
            ),
          ),
        },
      ),
    );
  }
}
