---
name: app-architecture
description: Use when writing, changing, reviewing or testing code in this Flutter app - a feature, page, widget, table, request, model, route, color, text, animation, notification or test - or when adding push messages, login with Google or Apple, maps, tracking, chat, calls, a feed, a shop, payments, photos or sharing, or preparing a release for the stores.
---

# App architecture

`AGENTS.md` has the rules. This page tells which guide and tool to use. The guides win over general advice about Flutter.

## Before you write code

1. Look for something that is there: `docs/helpers.md`, `lib/core/widgets/`, `modules/`.
2. A new feature: `dart run tool/make_feature.dart`. Then change what it wrote.
3. Something from the list of modules: `dart run tool/add_module.dart`. Read the steps it prints and tell the user what only they can do.

## Which guide

| Task | Read | Example in the code |
|---|---|---|
| data the user changes | `docs/database.md`, `docs/sync.md` | `lib/features/tasks/` |
| data that is only shown | `docs/state.md`, `docs/network.md` | `CachedNotifier`, `PagedNotifier` |
| a page, a tab, a guard, a link | `docs/routing.md` | `lib/features/auth/auth_feature.dart` |
| colors, dark mode, font | `docs/theming.md` | `lib/app/brand.dart` |
| movement | `docs/animations.md` | `lib/features/showcase/` |
| reminders, push | `docs/notifications.md` | `task_reminders.dart` |
| live data | `docs/realtime.md` | `modules/chat/` |
| points, streaks | `docs/gamification.md` | `game_rules.dart` |
| a kind of app | `docs/app-types.md` | |
| tests | `docs/testing.md` | `test/features/tasks_test.dart` |
| a release, permissions, store rules | `docs/release.md` | |
| Flutter or packages are old | `docs/upgrading.md` | |

## A table changed

Is the app in the stores? Then the change needs a migration, or users lose data or cannot open the app. `docs/database.md`, "Changing a table after a release".

## Done means

- `dart run tool/check.dart` passes.
- New behaviour has a test, and it failed before the change where that makes sense.
- The page was looked at in light and dark, or you say that you could not.
- Texts are in `app_en.arb`. Say which languages still need a translation.
