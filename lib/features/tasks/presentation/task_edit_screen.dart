import '../../../core/data.dart' show Value;
import '../../../core/ui.dart';
import '../controller/tasks_controller.dart';
import '../data/tasks_repository.dart';
import '../model/task_priority.dart';
import 'task_texts.dart';
import 'widget/task_tile.dart';

/// Adds a task, or changes the one with [id].
class TaskEditScreen extends ConsumerWidget {
  const TaskEditScreen({this.id, super.key});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) return _TaskForm(TaskActions.blank(), isNew: true);
    return AsyncView(
      value: ref.watch(taskProvider(id)),
      loading: const Scaffold(body: LoadingView()),
      builder: (task) => task == null
          // A reminder of a task that was deleted on another device.
          ? Scaffold(
              appBar: AppBar(),
              body: EmptyView(title: context.l10n.tasksGone),
            )
          : _TaskForm(task, isNew: false),
    );
  }
}

class _TaskForm extends ConsumerStatefulWidget {
  const _TaskForm(this.task, {required this.isNew});

  final Task task;
  final bool isNew;

  @override
  ConsumerState<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<_TaskForm> {
  final GlobalKey<FormState> _form = GlobalKey();

  /// What the user sees. Changes that arrive from the server while the form is
  /// open do not touch it.
  late final Task _before = widget.task;
  late Task _task = widget.task;
  bool _isSaved = false;

  void _change(Task task) => setState(() => _task = task);

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final actions = ref.read(taskActionsProvider);
    await (widget.isNew ? actions.add(_task) : actions.save(_task));
    if (!mounted) return;
    setState(() => _isSaved = true);
    _close();
  }

  Future<void> _delete() async {
    setState(() => _isSaved = true);
    final deleting = deleteTask(ref, _before);
    _close();
    await deleting;
  }

  void _close() {
    // The guard has to know first that there is nothing to lose.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.canPop() ? context.pop() : context.go('/');
    });
  }

  Future<void> _pickDue() async {
    final now = clock.now();
    final old = _task.dueAt?.toLocal();
    final day = await showDatePicker(
      context: context,
      initialDate: old ?? now,
      firstDate: old != null && old.isBefore(now) ? old : now,
      lastDate: now.plusMonths(120),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: old == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(old),
    );
    if (time == null) return;
    _change(
      _task.copyWith(dueAt: Value(day.at(time.hour, time.minute).toUtc())),
    );
  }

  Future<void> _setReminder({required bool isOn}) async {
    _change(_task.copyWith(hasReminder: isOn));
    if (!isOn) return;
    final messenger = ref.read(messengerProvider);
    final notifications = ref.read(notificationsProvider);
    final l10n = context.l10n;
    if (await notifications.askPermission()) return;
    if (mounted) _change(_task.copyWith(hasReminder: false));
    messenger.action(
      l10n.tasksRemindOff,
      label: l10n.tasksOpenSettings,
      onTap: notifications.openSettings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasDate = _task.dueAt != null;
    return LeaveGuard(
      hasChanges: _task != _before && !_isSaved,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isNew ? l10n.tasksNew : l10n.tasksEdit),
          actions: [
            if (!widget.isNew)
              IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
          ],
        ),
        body: PageWidth(
          child: Form(
            key: _form,
            child: ListView(
              padding: EdgeInsets.all(20.w),
              children: [
                AppTextField(
                  label: l10n.tasksTitle,
                  initialValue: _task.title,
                  hasFocusAtStart: widget.isNew,
                  capitalization: TextCapitalization.sentences,
                  validator: Validate(l10n).required,
                  onChanged: (text) =>
                      _change(_task.copyWith(title: text.trim())),
                ),
                const Gap(16),
                AppTextField(
                  label: l10n.tasksNote,
                  initialValue: _task.note,
                  capitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 6,
                  onChanged: (text) =>
                      _change(_task.copyWith(note: text.trim())),
                ),
                const Gap(20),
                SettingsGroup(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.event_outlined),
                      title: Text(l10n.tasksDue, style: AppText.body.w500),
                      subtitle: Text(
                        _task.dueAt?.friendlyText(l10n) ?? l10n.tasksNoDate,
                      ),
                      trailing: hasDate
                          ? IconButton(
                              tooltip: l10n.clear,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => _change(
                                _task.copyWith(
                                  dueAt: const Value(null),
                                  hasReminder: false,
                                  repeat: NotificationRepeat.never,
                                ),
                              ),
                            )
                          : null,
                      onTap: _pickDue,
                    ),
                    if (hasDate) ...[
                      SettingsSwitch(
                        icon: Icons.notifications_none,
                        title: l10n.tasksRemind,
                        value: _task.hasReminder,
                        onChanged: (isOn) => _setReminder(isOn: isOn),
                      ),
                      SettingsTile(
                        icon: Icons.repeat_rounded,
                        title: l10n.tasksRepeat,
                        value: _task.repeat.text(l10n),
                        onTap: _pickRepeat,
                      ),
                    ],
                  ],
                ),
                Text(l10n.tasksPriority, style: AppText.label),
                const Gap(8),
                SegmentedButton<TaskPriority>(
                  segments: [
                    for (final priority in TaskPriority.values)
                      ButtonSegment(
                        value: priority,
                        label: Text(priority.text(l10n)),
                      ),
                  ],
                  selected: {_task.priority},
                  showSelectedIcon: false,
                  onSelectionChanged: (value) =>
                      _change(_task.copyWith(priority: value.single)),
                ),
                const Gap(28),
                AppButton(label: l10n.save, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickRepeat() async {
    final repeat = await showOptions(
      context,
      title: context.l10n.tasksRepeat,
      selected: _task.repeat,
      options: [
        for (final repeat in NotificationRepeat.values)
          SheetOption(repeat, repeat.text(context.l10n)),
      ],
    );
    if (repeat != null) _change(_task.copyWith(repeat: repeat));
  }
}
