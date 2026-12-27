---
name: new-project
description: Use when starting a new app from this Flutter template, or when asked to transform, rename or rebrand it - changing the project name, package name, app display name, application ID or bundle identifier.
---

# New Project From This Template

`scripts/create_project.dart` does the renaming everywhere (pubspec, imports, Android, iOS, the name on the start screen). Never rename by hand or with find-and-replace.

## 1. Get three values

| Value | Example | Rule |
|---|---|---|
| Package name | `foodie_app` | snake_case |
| Display name | `Foodie` | shown under the icon and on the start screen |
| Organisation | `com.acme` | reverse domain; the app ID becomes `com.acme.foodie_app` |

If the user gave only an app name, derive the first two and ask for the organisation. The app ID cannot change after the first store release, and stores reject `com.example`.

## 2. Run the script from the template root

```bash
dart run .agents/skills/new-project/scripts/create_project.dart \
  --name foodie_app --display "Foodie" --org com.acme --out ../foodie_app
```

- `--out` copies the template to a new folder and leaves the template untouched. This is the default choice. Caches, keystores and this skill are not copied.
- `--in-place` renames the current folder. Use it only when the user says this folder is already the new project's copy.
- Exit code 1 lists old names that are left. Fix each one before going on.

## 3. Verify in the new folder

```bash
flutter pub get
dart run build_runner build
dart analyze --fatal-infos
flutter test
dart run tool/analyze_architecture.dart
flutter build apk --debug
```

## 4. Report what still belongs to the template

Renaming does not change these. Do the ones the user asked for and list the rest for them.

| What | Where |
|---|---|
| API server address (a placeholder) | `url` in `lib/networks/endpoints.dart` |
| Path that renews an expired login, if the backend has refresh tokens | `refreshToken()` in `lib/networks/endpoints.dart`, body in `_refresh()` in `lib/networks/dio/auth_interceptor.dart` |
| Brand colors: the first three | `assets/color/colors.xml`, then `dart run build_runner build` |
| Start screen that says "This is a template" | `lib/welcome_screen.dart`; the first screen is picked in `lib/loading_screen.dart` |
| Store needs: privacy policy link, "Delete account" if users can sign up, permission texts | store rules in `.agents/skills/app-architecture/recipes/README.md` |
| Launcher icons | `android/app/src/main/res/mipmap-*`, `ios/Runner/Assets.xcassets` |
| Title, links and author | `README.md`, `ARCHITECTURE_REPORT.md` |

## 5. When the project has its own features

`lib/features/example/` is the reference for the API → Rx → screen pattern. Keep it until the first real feature exists. To remove it (only if asked):

1. Delete `lib/features/example/`, `test/features/example/` and the example route test in `test/app_start_test.dart`.
2. Remove its import, constant and `case` from `lib/helpers/all_routes.dart`.
3. Remove its imports and objects from `lib/networks/api_acess.dart`, and `examples()` from `endpoints.dart`.
4. Run step 3 again.

When the start screen is replaced, update `test/app_start_test.dart` with it.

Build features with the `app-architecture` skill.
