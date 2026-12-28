# Theming and dark mode

One color is enough. The template makes the whole light and dark look from it and takes care that text stays readable.

```dart
// lib/app/brand.dart
const appThemes = [
  BrandTheme(
    id: 'main',
    name: 'Blue',
    primary: Color(0xFF2563EB),
    fontFamily: FontFamily.dMSans,
    corners: 12,            // 0 is square, 20 is very round
    hasPillButtons: false,
  ),
];
```

The user chooses light, dark or "like the phone" under **Settings > Appearance**. With more than one theme in the list they can choose the color too.

```dart
ref.read(themeProvider.notifier).setMode(ThemeMode.dark);
```

`themeMode` in `lib/app/setup.dart` sets what a new user sees.

## Colors in pages

Use the purpose, never a fixed color. Then dark mode needs no work at all:

```dart
Container(color: context.colors.surface)
Text('Hi', style: AppText.title.colored(context.colors.primary))
```

| Color | For |
|---|---|
| `primary`, `onPrimary` | main button, links, and what is written on it |
| `secondary`, `onSecondary` | accents |
| `background` | the page |
| `surface` | what lies on it: cards, bars, dialogs |
| `surfaceMuted` | quiet areas: input fields, placeholders |
| `border` | lines |
| `text`, `textMuted`, `textFaint` | normal, less important, hints |
| `success`, `warning`, `danger`, `info` | states |
| `colors.soft(color)` | a quiet background in this tone, for badges |

`tool/check.dart` finds fixed colors in pages. A photo or a map that needs one gets the comment `// architecture: ok, <reason>`.

## Changing single colors

```dart
BrandTheme(
  id: 'main',
  name: 'Blue',
  primary: AppColors.primary,
  dark: (colors) => colors.copyWith(background: Colors.black),
)
```

Every color can be changed, for light and dark separately.

## Colors from Figma

```sh
dart run tool/figma_import.dart --url "https://www.figma.com/design/..."
```

It adds the colors of a page to `assets/color/colors.xml` and shows which are used most. In code they are `AppColors.c2563EB`. Use them only in `lib/app/brand.dart`.

## Text

`AppText.display`, `headline`, `title`, `subtitle`, `body`, `label`, `caption`. Other sizes: `AppText.s20.bold`, `AppText.size(15).w500`. The tools work on every style: `.colored(...)`, `.lineHeight(1.4)`, `.steadyDigits` for numbers that change.

Text grows with the setting of the phone, up to 1.6 times. The tests open every page with big text.

A new font: put the file into `assets/fonts/`, add it to `pubspec.yaml`, run `tool/generate.dart`, and use `FontFamily.yourFont`.

## Values of your own

Something that changes with the theme but is not in the list, such as the color of a chart: write a `ThemeExtension` and return it in `BrandTheme.extensions`. Read it with `Theme.of(context).extension<ChartColors>()!`.

## The first moment

The splash screen follows the dark mode of the phone, too. Its colors are in `android/app/src/main/res/values/colors.xml` and `values-night/colors.xml`, on iOS in `LaunchScreen.storyboard`.
