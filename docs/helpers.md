# Helpers

Small things that are already there. `import '.../core/ui.dart'` in pages, `core/core.dart` elsewhere.

## Sizes

Figma shows a phone that is 375 wide. Write the numbers from there:

| | For |
|---|---|
| `16.w` | sideways: width, padding left and right |
| `16.h` | up and down |
| `16.r` | circles, icons, the same in both directions |
| `16.sp` | text |
| `const Gap(12)` | space between children of a row or column |

On a tablet things get a little bigger, not three times as big. `PageWidth` keeps text in the middle, `context.isWide` tells whether it is a tablet.

## Text

```dart
'ada lovelace'.titleCase        // Ada Lovelace
'Ada Lovelace'.initials         // AL
name.shortened(20)              // cut with ...
'4242424242424242'.masked()     // •••• 4242
text.orNull                     // null when it is empty
name.containsText('ada')        // search without capital letters
'Hello World!'.slug             // hello-world
```

## Dates

```dart
clock.now()                     // instead of DateTime.now(), so tests can set it
date.friendlyDay(l10n)          // Today, Tomorrow, 5 May
date.agoText(l10n)              // 5 min ago
date.timeText(l10n)             // 9:30 AM or 09:30
now.at(9, 30)                   // today at 9:30
date.plusDays(1)                // right on the days when the clock changes
date.plusMonths(1)              // 31 January becomes 28 February
date.daysFrom(other)
const Duration(seconds: 75).clockText  // 1:15
```

## Numbers and money

```dart
1234.5.text('de')               // 1.234,5
12800.compact('en')             // 12.8K
0.42.percent('en')              // 42%
1536.fileSize('en')
850.distance('en')              // 850 m, 1.2 km

const price = Money(1999, 'EUR');      // always the smallest unit
price * 3; price.percent(19);
price.split(3)                         // adds up to the same again
price.text('de')                       // 19,99 €
Money.tryParse('19,99', 'EUR')
```

Never use `double` for money. `0.1 + 0.2` is not `0.3`.

## Lists

`package:collection` is included: `firstWhereOrNull`, `sortedBy`, `groupListsBy`, `sum`, `whereNot`. And: `distinctBy`, `sumBy`, `separatedBy`, `sample`, `replaceWhere`, `moved(from, to)`.

## Places

`GeoPoint` with `distanceTo`, `bearingTo`, `isWithin`, `isInside(area)`, `lerp`. `decodePolyline` reads routes of Google and OSRM, `travelTime` estimates.

## Time and order

| | |
|---|---|
| `Debouncer` | runs after the user stopped typing |
| `Throttler` | runs at most once in a while |
| `Backoff` | pauses that grow |
| `retry(job)` | tries again |
| `Mutex` | one after the other |
| `Id.create()` | an id for a record, sorted by time |

## Forms

```dart
AppTextField(
  label: l10n.email,
  keyboardType: TextInputType.emailAddress,
  validator: Validate(l10n).email,
)
```

`Validate`: `required`, `email`, `phone`, `password`, `same`, `webAddress`, `minLength`, `number`, and `all([...])` for several. `InputFormat` for digits, decimals, cards, dates and user names while typing. `CodeField` for a code from a text message.

## Phone

`Links.open`, `email`, `call`, `sms`, `whatsApp`, `directions`, `openStore`. `Haptics`. `appLifecycleProvider`, `onlineProvider`, `appVersionProvider`, `todayProvider` (changes at midnight).

## Log

```dart
Log.d('Details'); Log.i('Started', tag: 'sync'); Log.w('Strange', error: e);
```

Passwords, tokens and card numbers are hidden. A finished app writes nothing to the console. It keeps the last lines in memory, so a crash report can bring them along.

## Parts of pages

`AppButton`, `AppCard`, `AppBadge`, `AppAvatar`, `AppImage`, `AppSearchField`, `AppDropdown`, `NoticeBox`, `SectionTitle`, `QuantityStepper`, `StarRating`, `Countdown`, `SettingsGroup`, `SettingsTile`, `SettingsSwitch`, `EmptyView`, `ErrorView`, `PullToRefresh`, `PagedListView`, `showAppSheet`, `showOptions`, `showConfirm`. All of them are in the showcase.
