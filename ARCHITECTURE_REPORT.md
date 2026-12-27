# Architecture Report

| | |
|---|---|
| **Project** | Flutter Template 1.0.0+1 |
| **Author** | Syed Raihan Ali |
| **Date** | December 28, 2026 |
| **Flutter** | 3.50.3 (stable) |
| **Dart** | 3.14.3 |
| **Pattern** | Feature-based, with RxDart for state |

This report describes what the code does today. For setup and commands see [README.md](README.md). For step-by-step coding rules see [app-architecture](.agents/skills/app-architecture/SKILL.md).

## 1. Summary

- Code is grouped **by feature**. Each feature owns its requests, state, models and screens.
- Every API call follows **one path**: endpoint, `api.dart`, `rx.dart`, `RxStreamBuilder`.
- State is **RxDart only**: one `BehaviorSubject` per API call.
- Shared code lives outside the features: components, theme, routes, storage and networking.

## 2. Layers

```
┌──────────────────────────────────────────────────────────┐
│ Screen          features/<name>/presentation/            │
│ shows state, sends user actions                          │
└───────────────▲───────────────────────┬──────────────────┘
                │ stream                │ method call
┌───────────────┴───────────────────────▼──────────────────┐
│ Rx              features/<name>/data/rx_*/rx.dart        │
│ holds the last response or error                         │
└───────────────▲───────────────────────┬──────────────────┘
                │ Map or error          │ method call
┌───────────────┴───────────────────────▼──────────────────┐
│ API             features/<name>/data/rx_*/api.dart       │
│ one request, returns the body as a Map                   │
└───────────────▲───────────────────────┬──────────────────┘
                │ Response              │ getHttp, postHttp, ...
┌───────────────┴───────────────────────▼──────────────────┐
│ Network         networks/dio/, endpoints.dart            │
│ server address, headers, token, timeouts, logging        │
└──────────────────────────────────────────────────────────┘
```

| Layer | May use | Must not |
|---|---|---|
| Screen | Rx objects, components, models | call `api.dart` or Dio, catch API errors |
| Rx | its own API class | build widgets |
| API | HTTP functions, `Endpoints` | keep state, contain URLs |

Compared with MVVM, the screen is the View and the Rx class is the ViewModel. There is no repository or use-case layer. Features do not import each other.

## 3. Folder structure

```
lib/
├── main.dart
├── loading_screen.dart
├── welcome_screen.dart
├── common_widgets/              18 files, see section 7
├── constants/
│   ├── app_constants.dart       app name and storage keys
│   ├── custome_theme.dart       theme of the whole app
│   ├── text_font_style.dart     text styles
│   └── validator.dart           form validators
├── features/
│   └── example/
│       ├── data/
│       │   ├── rx_get_example/  api.dart, rx.dart
│       │   └── rx_post_example/ api.dart, rx.dart
│       ├── model/               example_model.dart
│       └── presentation/        example.dart
├── gen/                         FlutterGen output
├── helpers/                     see section 8
└── networks/
    ├── api_acess.dart           all Rx objects
    ├── endpoints.dart           server address and paths
    ├── rx_base.dart             base class of every rx.dart
    ├── dio/                     client, HTTP functions, login handling, logger
    └── exception_handler/       Failure: every error and its message
```

Pieces of a screen that only one feature needs go in `presentation/widget/`.

## 4. Startup

1. `main()` sets up error reporting, opens the storage, loads the login (`Session.load()`), creates the Dio client and locks the app to portrait.
2. `MyApp` sets up ScreenUtil (design size 375 × 812), the theme, the routes and dark status bar icons.
3. `Loading` opens. For a logged-in user it runs `performPostLoginActions()`, for at most 10 seconds.
4. `Loading` shows `WelcomeScreen`. A real project picks its first screen here.

Login and logout both open `Routes.firstScreen`, so steps 3 and 4 run again and there is one place that picks the first screen.

On this first route the Android back button asks before closing the app.

## 5. State with RxDart

Each Rx class extends `RxResponseInt` and holds one `BehaviorSubject`. Its state decides what `RxStreamBuilder` shows:

| State of the subject | Screen shows |
|---|---|
| nothing yet, or cleared with `clean()` | loading animation |
| error (the first load failed) | failed animation, with "Try again" if `onRetry` is set |
| data, but empty | empty message |
| data | the content |

- Rx objects are created once in `api_acess.dart` and live as long as the app.
- A `BehaviorSubject` replays its last value, so a reopened screen shows the previous data while it reloads.
- Rx methods also return a `bool`. Screens that send data await it; screens that show data listen to the stream.

Rx methods run their request through one of three functions of the base class, which catch every error:

| Function | For | Behaviour |
|---|---|---|
| `fetch` | data on a screen | the newest call wins; a failed refresh keeps the shown data |
| `fetchMore` | the next page | appends; one at a time; a failure keeps the list |
| `send` | login, create, update, delete | every call counts; a failure only shows the message |

Answers that arrive after `clean()` or a logout are ignored, so one user's data can never appear for the next.

**Successful request**

```
screen → fetchExamples() → fetch() → GetExampleApi → getHttp → server
screen ← RxStreamBuilder ← dataFetcher ← toMap() ←───────────────┘
```

**Failed request**

```
any error → fetch() catches it → Failure.from(error)
                                   ├── toast with a readable message
                                   ├── failed state, if no data is shown yet
                                   └── returns false
```

## 6. Networking

**Client.** One Dio client, used through `getHttp`, `postHttp`, `putHttp`, `patchHttp` and `deleteHttp`. `requestHttp` adds upload progress, extra headers and cancelling. Connecting and waiting for an answer may take 30 seconds each, sending 2 minutes. The server address comes from `endpoints.dart` or `--dart-define=API_URL=...`.

**Answers.** `response.toMap()` accepts every 2xx answer: an object, a list (as `{"data": [...]}`) or nothing (`{}`). A body with `"success": false` counts as a failure.

**Errors.** `Failure` is the only error type. It has a `type` for the code and a `message` for the user: the server's own reason if there is a readable one (`errors`, `message`, `error`, `detail` or `msg`), otherwise a sentence for the status code or connection problem.

**Login.** `Session` keeps the access token and, if the backend sends one, the refresh token, in memory and in encrypted storage. They are left out of Android backups, and a new installation on iOS deletes tokens left over from the old one. `AuthInterceptor` adds the access token to every request to our own server, and handles its end:

```
401 on a request with a token
 ├── refresh token saved → ask for a new access token (once for all waiting requests)
 │     ├── received              → save it, repeat the requests; the user notices nothing
 │     ├── refused               → log out
 │     └── server not reachable  → stay logged in, show the error
 └── no refresh token            → log out
```

`Session.logout()` stops running requests, deletes the tokens and the user, clears all Rx data, closes every screen and opens the first one. A 401 without a token, such as a wrong password, is a normal error.

**Logger.** Prints requests and responses in debug builds only, and hides the token.

## 7. Components

| Group | Components |
|---|---|
| API states | `RxStreamBuilder`, `WaitingWidget`, `NotFoundWidget`, `NoDataWidget`, `NoInternetWidget` |
| Buttons | `CustomButton`, `CustomTexButton`, `CustomRichTextButton` |
| Input | `CustomTextFormField`, `CustomDropdown`, `CustomSearchField` |
| Bars | `CustomAppBar`, `CustomBottomNavBar` |
| Popups | `showConfirmDialog`, `showCustomBottomSheet`, `customToastMessage`, `loadingIndicatorCircle` |
| Images | `AppNetworkImage` |
| Routes | `UnknownRouteScreen`, for a route that does not exist |

**Design system.** Colors come from `assets/color/colors.xml`, text styles from `TextFontStyle`, sizes from ScreenUtil. The theme and the components follow `allPrimaryColor`, so one color rebrands the app. FlutterGen turns assets, colors and fonts into Dart names, so a wrong name fails when the app is built, not when it runs.

**Fonts.** DMSans, with Open Sans as the only fallback. Both are bundled, in Regular weight only.

## 8. Helpers

| Helper | Purpose |
|---|---|
| `all_routes.dart`, `navigation_service.dart` | named routes, navigation without a `BuildContext` |
| `di.dart` | GetIt setup, `appData` for plain data, `secureData` for secrets |
| `session.dart` | login state, tokens and logout |
| `post_login.dart` | requests that decide the first screen |
| `error_message_handler.dart` | shows an error as a toast |
| `error_reporting.dart` | the one place for uncaught errors |
| `loading_helper.dart` | blocking loader: `future.waitingForFutureWithoutBg()` |
| `helper_methods.dart` | exit question, portrait lock, status bar, keyboard |
| `time_converter.dart` | server times as text |
| `url_lunch.dart` | opens links, email and phone |
| `ui_helpers.dart` | spacing |

Google and Apple login, push notifications, location and photo picking need extra packages. They are ready files in [recipes](.agents/skills/app-architecture/recipes/README.md), with their setup and the store rules, and are copied into `lib/helpers/` when a project needs them.

## 9. Packages

| Package | Version | Used for |
|---|---|---|
| `rxdart` | ^0.28.0 | state |
| `dio` | ^5.11.1 | HTTP |
| `get_it` | ^9.3.0 | access to shared objects |
| `get_storage` | ^2.1.1 | settings and other plain data |
| `flutter_secure_storage` | ^11.2.0 | login tokens, encrypted |
| `intl` | ^0.20.3 | dates |
| `flutter_screenutil` | ^5.9.3 | sizes that follow the screen |
| `material_ui`, `cupertino_ui` | ^1.14.0, ^1.1.8 | Material and Cupertino widgets |
| `cupertino_icons` | ^2.0.0 | icons used by Cupertino widgets |
| `cached_network_image` | ^4.1.2 | network images |
| `lottie` | ^3.8.2 | animations |
| `url_launcher` | ^6.3.3 | external links |
| `flutter_gen_runner`, `build_runner` | ^5.15.1, ^2.17.2 | generated asset names (development) |
| `mocktail`, `flutter_lints` | ^1.0.5, ^6.0.0 | tests and code checks (development) |

`material_ui` and `cupertino_ui` replace `package:flutter/material.dart` and `package:flutter/cupertino.dart`, which are deprecated.

## 10. Quality checks

| Check | Result on December 28, 2026 |
|---|---|
| `dart analyze --fatal-infos` | no issues |
| `flutter test` | all 68 tests passed |
| `dart run tool/analyze_architecture.dart` | 41 of 41 checks passed |

The tests cover startup, the login storage, navigation, links, dates, the network layer (answers, errors, token renewal, logout, late answers), the example feature, the main components and the Figma import. `FakeApi` in `test/helpers/` answers requests, so the example tests run the real API, Rx and screen code without a network.
