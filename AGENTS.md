# Rules for working on this app

Flutter app, offline first. Riverpod without code generation, Drift, go_router, Dio. Read [docs/architecture.md](docs/architecture.md) before the first change.

## Commands

```sh
dart run tool/make_feature.dart <names> --fields "title:text,note:text?"   # never by hand
dart run tool/generate.dart     # after a change of a table, a text or an image
dart run tool/check.dart        # must pass before you say it is done
```

## Must

- `lib/core/` belongs to the template. Do not change it in a project. Use a setting, an override in `AppFeature.overrides`, or say what the template needs.
- Features do not import each other. Pages of others: `Routes`. News: `eventsProvider`. Common code: `lib/shared/`.
- Pages only watch providers and call actions. No request, no database in `presentation/`.
- What the user can change goes into a table and the outbox. What is only shown goes through `CachedNotifier` or `PagedNotifier`.
- Colors from `context.colors`, sizes with `.w .h .r .sp`, text styles from `AppText`, texts from `lib/l10n/app_en.arb` with the name of the feature in front.
- `clock.now()`, never `DateTime.now()`. `Money`, never `double`. `Log`, never `print`.
- Errors are a `Failure`. An action of the user runs in `messenger.attempt`.
- Import `material_ui`, not `flutter/material.dart` (comes with `core/ui.dart`).
- No secret in the code, in `config/` or in git.
- A bug that is fixed gets a test.

## Style

Short, simple English. Comments say why. Relative imports in `lib/`. `is`, `has`, `can` for yes or no.

## Look up

[Guides](docs/README.md): database, sync, network, state, routing, theming, notifications, testing, modules, release. Small functions that are already there: [docs/helpers.md](docs/helpers.md).
