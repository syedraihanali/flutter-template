# State

The template uses [Riverpod](https://riverpod.dev) without code generation. A provider holds something, widgets watch it and are rebuilt when it changes.

## Which provider

| What you have | Provider | Example in the template |
|---|---|---|
| rows of the database | `StreamProvider` | `tasksProvider` |
| one record, one answer | `FutureProvider.autoDispose.family` | `taskProvider(id)` |
| a list of the server that is only shown | `CachedNotifier` | `chatsProvider` (module chat) |
| a long list, page by page | `PagedNotifier` | `feedProvider` (module feed) |
| a small choice: a filter, a selection | `Notifier` | `taskFilterProvider` |
| something calculated from others | `Provider` | `dueTodayCountProvider` |
| actions, a service | `Provider` | `taskActionsProvider` |

Use `autoDispose` for data of one page. Leave it out for what the whole app needs.

State of one widget only, such as an open menu or the text of a field, stays in a `StatefulWidget`.

## In a page

```dart
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: AsyncView(
      value: ref.watch(tasksProvider),
      isEmpty: (tasks) => tasks.isEmpty,
      empty: EmptyView(title: context.l10n.tasksEmptyTitle),
      onRetry: () => ref.invalidate(tasksProvider),
      builder: (tasks) => ListView(...),
    ),
  );
}
```

- `ref.watch` in `build`: shows it and follows changes.
- `ref.read` in a tap: does something once.
- `ref.listen` in `build`: reacts, for example with a message.

`AsyncView` shows loading, error with "Try again", empty and data. After the first time it keeps the old data on the screen while new data loads.

## Actions

Wrap an action the user started in `messenger.attempt`. It shows the reason when it fails:

```dart
await ref
    .read(messengerProvider)
    .attempt(() => actions.save(task), success: l10n.saved);
```

`AppButton` shows a spinner and cannot be tapped twice while its `onPressed` runs.

| Call | Shows |
|---|---|
| `success`, `info`, `warning` | a short message |
| `error(e)` | the reason in the language of the user |
| `undo(text, onUndo)` | a message with "Undo" |
| `confirm(title: ...)` | a question, returns true or false |
| `whileLoading(future)` | blocks the page until it is done |

Prefer "Undo" over a question where you can. It is faster for everybody who meant it.

## Good to know

- A controller asks `ref.mounted` after every `await` before it changes `state`.
- Do not change another provider while one is being built.
- Close what you open with `ref.onDispose`.
