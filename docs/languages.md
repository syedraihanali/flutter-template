# Languages

The texts are in `lib/l10n/app_en.arb`. In a page: `context.l10n.tasksNew`.

## A new text

```json
"tasksNew": "New task",
"tasksOpenCount": "{count, plural, =0{Nothing to do} =1{1 task} other{{count} tasks}}",
"@tasksOpenCount": { "placeholders": { "count": { "type": "int" } } }
```

Then `dart run tool/generate.dart`, or just start the app. Begin the name with the feature, such as `tasks...`, so `remove_feature` can find it.

## A new language

1. Copy `app_en.arb` to `app_bn.arb` for Bengali and translate the values, not the names.
2. iOS: add the language to `CFBundleLocalizations` in `ios/Runner/Info.plist`.
3. `dart run tool/generate.dart`

That is all. **Settings > Language** appears by itself as soon as there are two. A text that is missing is shown in English, and `tool/check.dart` lists it.

## Right to left

Arabic, Hebrew, Farsi and Urdu turn the pages around. It works when you write `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional` with `start` and `end` where left and right differ.

## Numbers, dates, money

Never build them by hand. The helpers know what is usual in a language: `1234.5.text(l10n.localeName)`, `date.dayText(l10n)`, `price.text(l10n.localeName)`.

## Texts of the server

Every request has the header `Accept-Language`, so the server can answer in the right language.
