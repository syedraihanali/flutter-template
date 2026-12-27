# Flutter Template

A clean starting point for Flutter apps on Android and iOS. It comes with networking, RxDart state, routing, theming, reusable components, tests and one working example feature.

| | |
|---|---|
| **Author** | Syed Raihan Ali |
| **Date** | December 28, 2026 |
| **Flutter** | 3.50.3 (stable) |
| **Dart** | 3.14.3 |
| **Platforms** | Android, iOS 15.0 or newer |

How it works inside: [ARCHITECTURE_REPORT.md](ARCHITECTURE_REPORT.md)

## Run it

```bash
flutter pub get
flutter run
```

The app opens on one screen that shows the app name and "This is a template".

## Start a new project

Run this in the template folder. It copies the template to a new folder and renames everything: package, app name, Android and iOS IDs, and the name on the start screen. The template itself does not change.

```bash
dart run .agents/skills/new-project/scripts/create_project.dart \
  --name foodie_app --display "Foodie" --org com.acme --out ../foodie_app
```

With Claude Code, ask for "a new project called Foodie" instead.

Then, in the new project:

1. Set the server address: `url` in `lib/networks/endpoints.dart`. If the backend has refresh tokens, set `refreshToken()` there too.
2. Set the three brand colors at the top of `assets/color/colors.xml`, then run `dart run build_runner build`.
3. Replace the start screen: `lib/welcome_screen.dart`. The first screen is chosen in `lib/loading_screen.dart`.
4. Replace the launcher icons in `android/app/src/main/res/mipmap-*` and `ios/Runner/Assets.xcassets`.
5. Rewrite this README.

## Folders

```
lib/
  main.dart               startup
  loading_screen.dart     restores the session, picks the first screen
  welcome_screen.dart     start screen of the template
  common_widgets/         reusable components
  constants/              app name, storage keys, theme, text styles, validators
  features/example/       reference feature: GET, POST, model, screen
  gen/                    created by FlutterGen, never edit
  helpers/                routes, navigation, login session, storage, loader, dates, links, ...
  networks/               server address, HTTP client, errors, Rx base class and objects
assets/                   colors, fonts, icons, images, lottie
test/                     same layout as lib/, plus test helpers
tool/                     architecture check, signed build, Figma import
.agents/skills/           instructions for AI assistants
```

## Add a feature

Copy the shape of `lib/features/example/`:

1. Add the path to `lib/networks/endpoints.dart`.
2. Create `data/rx_<verb>_<subject>/api.dart` (the request) and `rx.dart` (the state).
3. Create the model in `model/`.
4. Register the Rx object in `lib/networks/api_acess.dart`.
5. Build the screen in `presentation/` with `RxStreamBuilder`.
6. Add the route name **and** its `case` in `lib/helpers/all_routes.dart`.
7. Add a test in `test/features/<feature>/`.

Every step with code is in [.agents/skills/app-architecture/SKILL.md](.agents/skills/app-architecture/SKILL.md).

## Login, notifications, location, photos

These need extra packages, so they are not in the app by default. Ready and tested files are in [.agents/skills/app-architecture/recipes/](.agents/skills/app-architecture/recipes/README.md), with the setup and the App Store and Google Play rules:

| File | For |
|---|---|
| `social_auth.dart` | Google and Apple login, account deletion |
| `notification_service.dart` | push notifications with Firebase |
| `location_service.dart` | location, address, distance |
| `image_service.dart` | photo from the gallery or camera |

Copy the one you need to `lib/helpers/`.

## Assets, colors and fonts

Put the file in the right `assets/` folder, or the color in `assets/color/colors.xml`, then run:

```bash
dart run build_runner build
```

Use the generated names, not strings:

```dart
Assets.images.placeholderImage.image(height: 80.h)
Lottie.asset(Assets.lottie.waiting)
AppColors.allPrimaryColor
FontFamily.dMSans
```

The main font is DMSans. Open Sans is the only fallback, for characters DMSans does not have. Both ship with the app.

## Commands

| Task | Command |
|---|---|
| Check the code | `dart analyze --fatal-infos` |
| Run the tests | `flutter test` |
| Check the architecture rules | `dart run tool/analyze_architecture.dart` |
| Release APK | `flutter build apk --release` |
| Use another server for one run or build | add `--dart-define=API_URL=https://staging.example.com` |
| Signed APK (creates the signing key) | `dart run tool/build_signed_apk.dart` |
| Signed App Bundle for Google Play | `dart run tool/build_signed_apk.dart --bundle` |
| Import colors and text styles from Figma | `dart run tool/figma_import.dart --token TOKEN --url "FIGMA_LINK"` |

The first three should pass before every commit.

### Figma import

- `TOKEN`: in Figma, Settings > Security > Personal access tokens. It is used for that run only and never saved.
- `FIGMA_LINK`: right-click the page or frame and choose Copy link. Keep the quotes around it.
- Add `--colors` or `--text` to import only one of them.

It only adds what is missing, so your own colors and styles stay as they are.
