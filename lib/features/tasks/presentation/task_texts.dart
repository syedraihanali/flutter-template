import '../../../core/ui.dart';
import '../model/task_priority.dart';

extension TaskPriorityText on TaskPriority {
  String text(AppLocalizations l10n) => switch (this) {
    TaskPriority.low => l10n.tasksPriorityLow,
    TaskPriority.normal => l10n.tasksPriorityNormal,
    TaskPriority.high => l10n.tasksPriorityHigh,
  };
}

extension RepeatText on NotificationRepeat {
  String text(AppLocalizations l10n) => switch (this) {
    NotificationRepeat.never => l10n.tasksRepeatNever,
    NotificationRepeat.daily => l10n.tasksRepeatDaily,
    NotificationRepeat.weekly => l10n.tasksRepeatWeekly,
    NotificationRepeat.monthly => l10n.tasksRepeatMonthly,
    NotificationRepeat.yearly => l10n.tasksRepeatYearly,
  };
}
