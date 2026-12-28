# Release and store rules

## Before the first release

1. `config/prod.json`: the address of the server.
2. `lib/app/app_info.dart`: support address and privacy page. Both stores want them inside the app.
3. Save the shape of the database: `dart run drift_dev make-migrations`, see [Database](database.md).
4. Crash reports: the module `firebase`, or set `ErrorReporting.reporter` for another service.
5. Try the release version on a real phone: `dart run tool/build_release.dart --apk`.

## Build

```sh
dart run tool/build_release.dart          # Google Play
dart run tool/build_release.dart --ios    # App Store, on a Mac
```

The first time it creates your key with a random password: `android/upload-keystore.jks` and `android/key.properties`. **Make a backup of both** in a password manager. They are in `.gitignore`. Whoever has them can publish updates as you.

The `.apk` is big, about 60 MB, because it holds the code for three kinds of phones. From Google Play a user gets only the part for their phone, about a third.

Every upload needs a higher build number: the number after `+` in `pubspec.yaml`, or `--build 42`.

Keep `build/symbols/` of every version. Without it the error reports of this version cannot be read. For Crashlytics: `firebase crashlytics:symbols:upload --app=<id> build/symbols`.

Ask old versions to update: the server answers with 426, and the app shows "Please update".

## Security

- **Nothing in the app is secret.** `config/*.json`, texts and code can be read by anyone. Keys that cost money or open something belong on the server.
- The server checks every right. Hiding a button is not protection.
- Tokens are in the encrypted storage of the phone (`SecretStore`), never in settings or the log.
- Everything goes through `https`. Android backups leave out the database and the tokens, see `res/xml/`.
- The log hides passwords, tokens and card numbers.
- `runtime` permissions only when the user taps something that needs them.

## Settings of Android and iOS

| | Android | iOS |
|---|---|---|
| Oldest version | what Flutter supports, now Android 7 | 15.0 |
| Settings | `android/app/build.gradle.kts` | Xcode, `ios/Runner/Info.plist` |
| Permissions | `AndroidManifest.xml` | texts in `Info.plist` |

`compileSdk` is 37, because the notifications need it. `targetSdk` follows Flutter, now 36. Portrait only is set in `AppSetup.orientations`. Android ignores that on tablets and foldables, so pages have to work in every shape. The tests check that.

## Rules of the stores

Checked on December 28, 2026. They change several times a year, so read the linked pages before a release.

**Permissions, both stores**

- Ask when the user taps the function, not at the start, and only for what it needs.
- A "no" is final. The app goes on and offers another way, such as typing an address.
- Opening the settings is allowed only after a tap on a button that says so.
- Apple: a page that explains the question has one button, "Continue" or "Next", that opens it. No "Allow", no "Not now".

**Accounts**

- An app where users create an account needs **Delete account** inside the app. It is on the settings page. Google Play also wants a web page for it.
- Apple: an app with a Google login has to offer Sign in with Apple as well.
- Apple: do not force a login for functions that work without one. `REQUIRES_LOGIN` controls that.

**Paying**

- Digital content and functions go through the stores, real goods must not. See [Modules](modules.md).
- A subscription page shows price, period and how to cancel, and a button "Restore purchases".

**Content of users**

- A way to report and to block, rules the user accepts, and an answer within 24 hours.

**Notifications**

- The app works without them. Advertising needs its own yes and a switch. Nothing private in the text.

**Location on Google Play**

- Prefer the rough position. Every app with `ACCESS_FINE_LOCATION` has to explain it in the Play Console, from January 27, 2027 at the latest.
- Apps for Android 17 (API 37) use the location button of Android for a precise position that is needed once.
- Position in the background needs a separate approval with a video.

**Other**

- Google Play takes only apps with target API 36 or newer since August 31, 2026.
- An iOS app must not close itself.
- Both stores ask which data you collect. Answer for the packages too, such as Firebase.

Sources: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [Apple on permissions](https://developer.apple.com/design/human-interface-guidelines/privacy), [Apple on deleting accounts](https://developer.apple.com/support/offering-account-deletion-in-your-app/), [Play on location](https://support.google.com/googleplay/android-developer/answer/17033915), [Play on deleting accounts](https://support.google.com/googleplay/android-developer/answer/13327111), [Play target API](https://support.google.com/googleplay/android-developer/answer/11926878).
