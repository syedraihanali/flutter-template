# Architecture

## Four folders

```
lib/
  app/        what makes this app different: brand, features, routes, database
  core/       the engine. The same in every project, replaced by updates
  shared/     code of this project that several features use (made when needed)
  features/   the product, one folder for each part
  gen/        written by programs, never edit
  main.dart   one line
```

Who may use whom:

| | app | core | shared | own feature | other feature |
|---|:-:|:-:|:-:|:-:|:-:|
| **core** | no | yes | no | no | no |
| **shared** | routes | yes | yes | no | no |
| **a feature** | routes | yes | yes | yes | **no** |
| **app** | yes | yes | yes | yes | yes |

`dart run tool/check.dart` checks this table.

Two rules carry most of the weight:

- **Core knows nothing about the app.** So `lib/core/` can be replaced by a newer version of the template, years later. Never change it in a project. What you need from it is a setting, a provider that you override, or a change of the template.
- **Features do not know each other.** So one can be deleted or rebuilt without fear. They still work together, see below.

## A feature

```
features/tasks/
  tasks_feature.dart     what the rest of the app sees of it
  model/                 plain classes, no Flutter pages, no database
  data/                  table, repository, sync: everything that loads or saves
  controller/            providers: what the pages show and what the user can do
  presentation/          pages
    widget/              parts of pages
```

Data flows in one direction:

```
page  ->  controller  ->  repository  ->  database  ->  provider  ->  page
                                      \-> outbox -> sync -> server
```

A page never loads or saves anything itself. It watches providers and calls methods. Leave out folders a feature does not need: a calculator has only `presentation/`.

`tasks_feature.dart` extends `AppFeature` and overrides what it needs:

| Member | What it adds |
|---|---|
| `tabs`, `routes` | pages |
| `redirect` | sends the user somewhere else first, such as the login |
| `syncHandlers` | tables that sync with the server |
| `homeCards`, `settings`, `loginOptions` | parts of the start, settings and login page |
| `wrapApp` | something above every page, such as a call |
| `startupSteps` | work before the first page. Keep it short |
| `overrides` | replaces a part of the core |
| `onStart`, `onLogin`, `onLogout` | work at these moments |

The list in [lib/app/features.dart](../lib/app/features.dart) switches a feature on. Remove its line and it is gone. `dart run tool/remove_feature.dart <name>` deletes it completely.

## Features that work together

| Need | Way |
|---|---|
| open a page of another feature | `context.push(Routes.task(id))` |
| tell others that something happened | `ref.read(eventsProvider).emit('task_completed', {'id': id})` |
| react to it | `ref.read(eventsProvider).on('task_completed').listen(...)` |
| show something on the start page | `homeCards` |
| use the same widget or service | move it to `lib/shared/` |

## How the app starts

1. `main()` calls `bootstrap(createSetup())`. Errors are caught from the first line on.
2. While the splash screen is visible: settings, version, login and the `startupSteps`. Nothing here waits for the server.
3. The first page opens.
4. After that the features start (`onStart`) and the sync begins.

When step 2 fails, the user sees an error with "Try again" and not a white screen.

## Small and big apps

**Small** (a tool, a calculator): `--minimal`, one feature, no server. The rest costs nothing: what is not used is not in the finished app.

**Big** (many people, many features): the folders of the features are the borders between teams. When building takes long, a feature can move into its own package, because it already knows nobody:

```
packages/
  core/      lib/core/
  shop/      lib/features/shop/
```

Do that when it hurts, not before.

## Style

- Names say what something is, comments say why. Short, simple English.
- `final class` for data, immutable, with `const` constructors.
- Yes or no values start with `is`, `has` or `can`.
- Sizes from Figma get `.w`, `.h`, `.r` or `.sp`, see [Helpers](helpers.md).
- Errors are a `Failure`. Nobody catches one just to hide it.
- Every text of the user interface is in `lib/l10n/`.
