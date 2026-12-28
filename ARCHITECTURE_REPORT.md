# Architecture report

| | |
|---|---|
| **Author** | Syed Raihan Ali |
| **Date** | December 28, 2026 |
| **Flutter** | 3.50.4, Dart 3.14.4 |

What the template looked like, what changed, and how it was checked. How it works today is in [docs/](docs/README.md).

## Before and after

| | First version | Now |
|---|---|---|
| **Without internet** | errors | everything works, changes are sent later |
| **State** | RxDart, a global object for each request | Riverpod, every part can be replaced in a test |
| **Data on the device** | `get_storage` for settings | SQLite with Drift, encrypted storage for tokens |
| **Requests** | login renewal, one error type | also repeats, idempotency keys, saved answers, errors for each field |
| **Dark mode** | none | from one color, with readable contrast |
| **Pages** | names and arguments | addresses: links, notifications, guards, tabs that keep their place |
| **Start** | loading screen | splash screen follows dark mode, "Try again" when it fails |
| **Notifications** | a recipe | included, with repeats and links |
| **Login, maps, chat, calls, shop, payments** | four recipes | fourteen modules, added by a command |
| **Languages** | texts in the code | ready for every language, right to left as well |
| **New feature** | 7 steps by hand | one command |
| **Release key** | password `12345678`, allowed into git | random password, stays out of git |
| **Updates** | by hand | `tool/update_core.dart` |

## The parts

```
        lib/app/          brand, features, routes, database
           |
  +--------+---------+
  |                  |
lib/features/      lib/shared/
  |                  |
  +--------+---------+
           |
        lib/core/         knows none of the others
```

- **Data:** page > controller > repository > database > page. The server only talks to the database, through outbox and sync.
- **Features** know the core and themselves. They meet through routes, events and `lib/shared/`.
- **Core** gets everything it needs from `AppSetup`, so it can be replaced.

The rules are checked by `tool/analyze_architecture.dart`.

## Problems of the first version

It was tidy: one way for every request, one error type, one renewal of the login at a time. What was missing for an app that grows for years:

1. The tool for signed builds made a key with the password `12345678` and removed the line that keeps it out of git. **An app that was published with such a key should ask Google for a new upload key.**
2. Without internet nothing could be loaded or saved, and what the user typed was lost.
3. Colors and text styles were fixed in the pages, so dark mode would have meant changing every page.
4. Texts were written into the pages, in English only.
5. State lived in global objects. A test could not replace one of them.
6. A feature needed seven steps in six files, and a forgotten one was only noticed when the app ran.
7. Reminders, push messages, maps or photos were code to copy by hand.

## How it was checked

On December 28, 2026, on Linux:

| Check | Result |
|---|---|
| `dart run tool/check.dart`: format, analyzer, architecture, texts, 163 tests | everything is fine |
| Every page on a phone, a small dark phone, a tablet and with big text | nothing overflows |
| Pictures of the main pages, light and dark | looked at, one by one |
| Debug APK, and release APK with its own key | both build, the signature is right |
| All fourteen modules in one project | analyzer and module tests pass |
| Release APK with every module except `calls` | builds |
| A new project with modules, and one with `--minimal` | created, all their checks pass |
| Two features from `make_feature`, then a new column in a released table | the migration test passes |
| `update_core` on an older project | works, and stops when the core was changed there |

The checks found real mistakes, which are fixed and have a test: two tabs with a floating button broke the way to a new page, a plugin that never answers blocked the logout, and a late answer could overwrite a newer position on the map.

### Not checked yet

- **A real phone.** Everything ran in tests, not on a device. Look first at notifications, the splash screen and fingerprint login.
- **iOS.** It needs a Mac. The settings are prepared, but it has never been built.
- **`calls` on Android.** Its package loads a part from jitpack.io, which the network of the test computer does not allow. Its Dart code and tests are fine.
- **Real services.** Firebase, Stripe, the stores, and the login with Google and Apple need your accounts. The server in the tests is a pretend one.
