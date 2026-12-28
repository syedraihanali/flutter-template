# Gamification

Points, levels, a daily goal, a streak and achievements. It works without internet, because it only counts what is in the database.

## Points for your app

`lib/features/gamification/model/game_rules.dart`:

```dart
static const Map<String, int> points = {
  'task_completed': 10,
  'lesson_finished': 25,
};
```

The names are events. A feature sends them and does not know about points:

```dart
ref.read(eventsProvider).emit('lesson_finished', {'id': lesson.id});
```

- An `id` counts only once. Checking a task again and again gives nothing.
- `undo` takes points back: `{'task_reopened': 'task_completed'}`.

## Achievements

```dart
Achievement(
  id: 'ten_lessons',
  icon: Icons.school_rounded,
  title: (l10n) => l10n.gamificationTenLessons,
  text: (l10n) => l10n.gamificationTenLessonsText,
  progress: (state) => state.countOf('lesson_finished') / 10,
)
```

`state` knows points, level, days, streak and how often something happened. A new achievement also counts what the user did before, as long as the event is in `points`.

## What the user sees

- A card on the start page with level, points of today and streak.
- The page **Progress** with the last days and all achievements.
- A celebration with confetti for a new level, an achievement or a reached goal.

## Doing it well

- Give points for what helps the user, not for opening the app.
- A streak that is lost once makes many people stop. Think about a day off, or keep the best streak visible, as here.
- Let people switch it off if your app is for work. Removing the feature is one command: `dart run tool/remove_feature.dart gamification`.
- Points that are worth money have to be counted on the server. A phone can be manipulated.
