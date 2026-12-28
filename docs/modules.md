# Modules

Parts that only some apps need. They are not in the app until you add them, so a small app stays small.

```sh
dart run tool/add_module.dart             # shows all of them
dart run tool/add_module.dart firebase    # adds one
```

The tool copies the code into `lib/`, adds the packages, the texts, the pages and the settings of Android and iOS, and prints what you have to do yourself, such as creating an account. From then on the code is yours. Change it as you like.

| Module | What you get | Accounts and costs |
|---|---|---|
| `firebase` | push messages, crash reports, analytics with a switch for the user | Firebase, free |
| `social_login` | "Continue with Google" and "Continue with Apple" | Google Cloud, Apple Developer |
| `media` | take a photo, choose pictures, pick a file | |
| `location` | where the user is, address of a place and back | |
| `live_tracking` | a courier or a friend moving on a map, with the time until arrival | a map provider for the finished app |
| `chat` | conversations that work offline, live messages, "is typing" | |
| `calls` | voice and video from phone to phone | a TURN server for the finished app |
| `feed` | posts with photos and likes, report and block | |
| `shop` | products, search, a cart, orders that are never sent twice | |
| `stripe_payments` | cards, Apple Pay, Google Pay for real goods | Stripe, a part of each payment |
| `store_purchases` | premium, subscriptions and digital goods | 15 to 30 % for the stores |
| `share` | share texts and files, ask happy users for stars | |
| `biometric_lock` | opens the app only with finger, face or code | |
| `background_sync` | syncs every few hours, also while the app is closed | |

`live_tracking` brings `location` with it, and `feed` brings `media`.

## What the server has to do

Every module prints it. The common rules are in [Network](network.md), [Sync](sync.md) and [Live data](realtime.md). The addresses are in the `data/` or `controller/` files of the module, change them if yours are different.

## Details

### firebase

Without `flutterfire configure` the app starts normally and logs that Firebase is missing. Firebase replaced the old registration tokens with ids of the installation in 2026. Send with the field `fid`: Admin SDK for Node 14.1, Java 9.10, Python 7.5, Go 4.21 or .NET 3.6 and newer. Delete an id when sending answers `UNREGISTERED`.

Release builds need Java 21. With Java 17 the build fails in `lintVitalAnalyzeRelease`. This changes it for all Flutter projects on the computer:

```sh
flutter config --jdk-dir /path/to/jdk-21
```

### social_login

- Google shows "cancelled" right after choosing an account when a fingerprint is missing. `dart run tool/build_release.dart --sha` shows the ones of your key. Add those of the debug key and of Google Play as well.
- Apple wants its button in every iOS app with a Google login, next to it and not smaller.

### live_tracking

The maps come from OpenStreetMap. Its servers are run by volunteers and are fine for trying, not for an app with many users. Providers such as MapTiler, Stadia or Thunderforest have free plans. Pass the address in `config/*.json`:

```json
{ "MAP_TILES": "https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=..." }
```

Change the attribution in `tracking_map.dart` to what the provider wants. Limit the key to your app on the website of the provider, because everybody can read it.

### calls

Works between two people while both have the app open. For a phone that rings while the app is closed you need `firebase` and a package that shows the call screen of the phone, `flutter_callkit_incoming`. For more than two people use a media server such as [LiveKit](https://livekit.io) and write a `CallMedia` for it.

About one call in six needs a TURN server, because the network of a company or a mobile provider blocks the direct way. `coturn` is free to run yourself.

### stripe_payments or store_purchases

This is a rule of the stores and not a choice: goods and services outside of the app go through Stripe. Digital content, premium functions and subscriptions go through the stores.

## A module of your own

A folder in `modules/` with the files in the same places as in the project, and a `module.json`:

| Key | Meaning |
|---|---|
| `title`, `description` | shown in the list |
| `requires` | other modules it needs |
| `packages` | `["image_picker:^1.2.4"]` |
| `feature` | `{"import": "features/x/x_feature.dart", "class": "XFeature"}` |
| `tables`, `routes`, `texts` | what goes into `lib/app/` and `lib/l10n/` |
| `android` | `permissions`, `features`, `queries`, `activity`, `application`, `dependencies`, `fragmentActivity`, `appCompatTheme` |
| `ios` | `{"info": {...}}` for `Info.plist` |
| `steps` | what is left for people |

Tests import `package:template_flutter/`, the tool changes that name.
