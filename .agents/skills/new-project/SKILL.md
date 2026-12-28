---
name: new-project
description: Use when starting a new app from this Flutter template, or when asked to transform, rename or rebrand it - changing the project name, package name, app display name, application ID or bundle identifier.
---

# New project from this template

`tool/create_project.dart` changes the name everywhere. Never rename by hand or with find and replace.

## 1. Three values

| Value | Example | Rule |
|---|---|---|
| `--name` | `foodie_app` | small letters and `_` |
| `--display` | `Foodie` | below the icon |
| `--org` | `com.acme` | the domain turned around. The id becomes `com.acme.foodie_app` |

If the user gave only a name, derive the first two and ask for the organisation. The id cannot change after the first release, and Google Play refuses `com.example`.

## 2. What is in it

Ask what kind of app it is, or take it from what they said. `docs/app-types.md` says which features and modules fit. Leave out what is not needed:

```sh
dart run tool/create_project.dart \
  --name foodie_app --display "Foodie" --org com.acme --out ../foodie_app \
  --without gamification,showcase --with location,firebase
```

- `--out` copies the template and leaves it as it is. Take this one normally.
- `--in-place` renames this folder. Only when the user says it is already the copy.
- `--minimal` keeps only home and settings.

It creates the code and runs all checks. When it stops, read the reason and fix it before you go on.

## 3. Then

Do these when the user has told you enough, otherwise list them:

1. Main color, font and corners: `lib/app/brand.dart`
2. Address of the server: `config/dev.json`
3. Support address and privacy page: `lib/app/app_info.dart`
4. Icon: `android/app/src/main/res/mipmap-*/`, `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
5. The steps every added module printed. Accounts, keys and contracts are for the user.
6. `git init` and a first commit, so later changes of the tools can be seen.

Build features with the `app-architecture` skill.
