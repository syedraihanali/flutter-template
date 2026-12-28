import '../../app/routes.dart';
import '../../core/data.dart' show SyncHandler, outboxProvider;
import '../../core/ui.dart';
import 'controller/task_reminders.dart';
import 'controller/tasks_controller.dart';
import 'data/tasks_repository.dart';
import 'data/tasks_sync.dart';
import 'presentation/task_edit_screen.dart';
import 'presentation/tasks_screen.dart';
import 'presentation/widget/due_today_card.dart';

/// Tasks with reminders that work without internet.
///
/// It is the example for every feature whose data belongs to the user: the
/// screens only read the database, every change is saved there first, and the
/// sync does the rest. docs/database.md explains it step by step.
final class TasksFeature extends AppFeature {
  const TasksFeature();

  @override
  String get name => 'tasks';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.tasks,
      label: (l10n) => l10n.tasksTab,
      icon: Icons.check_circle_outline_rounded,
      selectedIcon: Icons.check_circle_rounded,
      badge: dueTodayCountProvider,
      builder: (_, _) => const TasksScreen(),
    ),
  ];

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.newTask,
      (_) => const TaskEditScreen(),
      transition: AppTransition.slideUp,
    ),
    appRoute(
      Routes.task(':id'),
      (state) => TaskEditScreen(id: state.pathParameters['id']),
    ),
  ];

  @override
  List<Widget> get homeCards => const [DueTodayCard()];

  @override
  List<SyncHandler> syncHandlers(Ref ref) => [
    TasksSync(
      ref.watch(apiClientProvider),
      ref.watch(outboxProvider),
      ref.watch(tasksRepositoryProvider),
    ),
  ];

  @override
  Future<void> onStart(Ref ref) async => ref.read(taskRemindersProvider);

  @override
  Future<void> onLogout(Ref ref) => ref.read(taskRemindersProvider).cancelAll();
}
