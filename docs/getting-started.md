# Getting started

## Run the template

You need Flutter 3.50 or newer.

```sh
flutter pub get
flutter run
```

It opens without a server: everything stays on the device. Look at the pages, then open **Settings > Showcase**, which shows every component in light and dark mode. The showcase and the developer page are only there in test builds.

## Make a project

```sh
dart run tool/create_project.dart \
  --name foodie_app --display "Foodie" --org com.acme --out ../foodie_app
```

It copies the template and changes the name everywhere: package, ids for both stores, the name below the icon. Then it creates the code, runs all checks and says what is left.

| Option | |
|---|---|
| `--minimal` | only home and settings, without the samples |
| `--without gamification,showcase` | without these features |
| `--with firebase,location` | with these [modules](modules.md) |
| `--in-place` | renames this folder instead of making a copy |

## The first ten minutes

1. **Color and font.** Change `primary` in [lib/app/brand.dart](../lib/app/brand.dart). Light and dark mode follow. More: [Theming](theming.md).
2. **Icon.** Replace the pictures in `android/app/src/main/res/mipmap-*/` and `ios/Runner/Assets.xcassets/AppIcon.appiconset/`. The package `flutter_launcher_icons` makes all sizes from one picture.
3. **Icon of notifications.** `android/app/src/main/res/drawable/ic_notification.xml` has to be a white shape on a transparent background.
4. **Server.** Put its address into `API_URL` in `config/dev.json`, then run

   ```sh
   flutter run --dart-define-from-file=config/dev.json
   ```

   Without an address the app has no server and no login. With one, the login page comes first. `"REQUIRES_LOGIN": "false"` changes that.
5. **Links.** Support address, privacy page and terms: [lib/app/app_info.dart](../lib/app/app_info.dart). Empty ones are hidden.

## The first feature

```sh
dart run tool/make_feature.dart notes --fields "title:text,note:text?,readOn:date?"
```

This writes a table, a list, a form, the sync with the server and tests, and adds a tab. It works at once. Open `lib/features/notes/` and change it.

There are three kinds:

| Kind | For | Example |
|---|---|---|
| `stored` (default) | data the user changes. It works offline and syncs | tasks, notes, orders of a waiter |
| `online` | a list and a page of the server. The last answer is shown offline | news, products, search |
| `empty` | one page | about, a calculator |

## Every day

```sh
dart run tool/generate.dart --watch   # while you change tables, texts or images
dart run tool/check.dart              # before you commit
```

`config/*.json` belongs to the finished app, so anyone can read it. Never put a secret there. Keys of your own servers stay on the server.
