# Flutter Template

A starting point for Flutter apps of every size, for Android and iOS. It works **without internet first**: everything is saved on the device, shown at once, and sent to a server when there is one.

| | |
|---|---|
| **Author** | Syed Raihan Ali |
| **Flutter** | 3.50 or newer |
| **Platforms** | Android 7, iOS 15 or newer |
| **Built with** | Riverpod, Drift (SQLite), go_router, Dio |

## Try it

```sh
flutter pub get
flutter run
```

It runs without a server. **Settings > Showcase** shows every component in light and dark.

## Make your app

```sh
dart run tool/create_project.dart \
  --name foodie_app --display "Foodie" --org com.acme --out ../foodie_app
```

Then, in the new project:

```sh
dart run tool/make_feature.dart notes --fields "title:text,note:text?"   # works at once
dart run tool/add_module.dart firebase                                  # push messages
dart run tool/check.dart                                                # before a commit
```

The first ten minutes, step by step: [docs/getting-started.md](docs/getting-started.md)

## What is inside

- **Offline first.** Changes are saved locally, wait in an outbox and sync by themselves, in the right order and never twice.
- **Dark mode from one color.** Set the main color, the rest is calculated so text stays readable.
- **Login**, first pages, settings, tasks with reminders, gamification: complete examples you can keep or delete with one command.
- **Notifications** without internet: once, daily, weekly, with a page that opens on a tap.
- **Live connection** that comes back by itself, for chat, tracking and prices.
- **Animations**, 50 components, helpers for dates, money, places and text.
- **Languages**, right to left, big text, screen readers, tablets.
- **Tools** that write features and models, build for the stores and update the template later.
- **Tests** that open every page in four looks.

## Modules

Added only when you need them: `dart run tool/add_module.dart <name>`

`firebase` · `social_login` · `media` · `location` · `live_tracking` · `chat` · `calls` · `feed` · `shop` · `stripe_payments` · `store_purchases` · `share` · `biometric_lock` · `background_sync`

## Folders

```
lib/
  app/        what makes your app different: brand, features, routes, database
  core/       the engine, replaced by updates of the template
  features/   the product, one folder for each part
  shared/     code several features use (made when needed)
config/       address of the server for test and production
modules/      parts to add
tool/         scripts
docs/         guides
test/
```

## Guides

[All guides](docs/README.md) · [Architecture](docs/architecture.md) · [Database](docs/database.md) · [App types](docs/app-types.md) · [Theming](docs/theming.md) · [Modules](docs/modules.md) · [Release](docs/release.md) · [Upgrading](docs/upgrading.md)

Coming from the RxDart version: [docs/migration.md](docs/migration.md)
