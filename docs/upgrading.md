# Upgrading

An app that is updated a little every few months stays easy to change for years. One that is not updated for two years is a project of its own.

## Every month

```sh
flutter pub upgrade
dart run tool/check.dart
```

## Every new Flutter version, about every three months

1. `flutter upgrade`
2. `flutter pub outdated`, then `flutter pub upgrade --major-versions`
3. `dart fix --apply`
4. `dart run tool/check.dart`
5. Try the app on a phone. Read the changelog of packages with a new first number.

Wait two weeks after a big Flutter release, the packages need that time too.

## A newer template

```sh
dart run tool/update_core.dart --from https://github.com/syedraihanali/flutter-template
```

It replaces `lib/core/`, `modules/`, `tool/`, `docs/` and the test helpers, and adds the texts and packages that the new core needs. Your features, `lib/app/` and the settings of Android and iOS stay. Then `git diff` shows what changed.

It stops when somebody changed `lib/core/` in the project. Move such a change into the template, then every project gets it.

When a table of the core changed, the database needs a new version, see [Database](database.md).

## Why each package is there

One package for one job, and most of them are used in one file only. So one that is abandoned can be replaced there.

| Package | For | Used in | If it is abandoned |
|---|---|---|---|
| `flutter_riverpod` | state | everywhere | The one that is hard to replace. It is the most used one of its kind |
| `go_router` | pages | `core/routing/` | From the Flutter team. Pages only know `context.push` and `Routes` |
| `drift`, `drift_flutter`, `sqlite3` | database | `core/database/`, `data/` | The data is a normal SQLite file |
| `dio` | requests | `core/network/` | `http`, behind `ApiClient` |
| `web_socket_channel` | live data | `socket_connection.dart` | from the Dart team |
| `connectivity_plus` | online or offline | `connectivity.dart` | |
| `shared_preferences` | settings | `key_value_store.dart` | from the Flutter team |
| `flutter_secure_storage` | tokens | `secret_store.dart` | behind `SecretStore` |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | notifications | `notifications.dart` | behind `Notifications` |
| `material_ui` | buttons, pages | everywhere | Material left the Flutter SDK in 2026, this is the official package |
| `cached_network_image` | pictures | `app_image.dart` | behind `AppImage` |
| `url_launcher`, `package_info_plus`, `path_provider` | the phone | one file each | |
| `intl`, `collection`, `clock` | texts, lists, time | | from the Dart team |

Before you add one: is it a small function you can write yourself? Is it maintained, and by whom? Does it work without Google services? Then hide it behind a class of your own.

`connectivity_plus` stays below 7.3.2 until `geolocator` works with the same version of `dbus`.

## Things that come

- **Kotlin:** Flutter will build Kotlin by itself. `in_app_review` (module `share`) and `flutter_webrtc` (module `calls`) still bring their own plugin, so watch for new versions.
- **CocoaPods** gets no new packages since December 2, 2026. Flutter uses Swift Package Manager.
- **Android 17:** see "Location" in [Release](release.md) when `targetSdk` becomes 37.
