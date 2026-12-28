# Testing

```sh
flutter test                              # everything, about 20 seconds
flutter test test/features/tasks_test.dart
dart run tool/check.dart                  # format, analyzer, architecture, texts and tests
```

## What is tested already

- **Every page** of every feature in four looks: a phone, a small dark phone, big text, a tablet. A new page is included by itself. An overflow or a crash fails the test.
- The app starts without each single feature.
- The core: requests, login, outbox, sync, database, live connection, notifications, helpers.

## The whole app in memory

`TestApp` uses the real code with a fake server and an empty database:

```dart
test('an order is only sent once', () async {
  final app = startedApp(
    server: FakeServer((request) => switch (request.path) {
      '/orders' => (201, {'id': '1'}),
      _ => (404, <String, Object>{}),
    }),
  );
  await app.read(cartActionsProvider).order();
  expect(app.server.log, ['POST /orders']);
});
```

| | |
|---|---|
| `startedApp()` | somebody who has seen the first pages. `TestApp()` is a new user |
| `app.read(provider)` | any `Provider`. Others: `app.container.read(...)` |
| `app.server.isOffline = true` | no internet. `app.connection.add(false)` tells the app |
| `app.server.log`, `requests` | what was sent |
| `app.notifications.scheduled` | planned notifications |
| `overrides: [...]` | replaces a provider, such as the camera |

## Pages

```dart
testWidgets('add a note', (tester) async {
  tester.useScreen(phone);
  final app = startedApp();
  await app.open(tester, path: Routes.notes);
  await tester.tap(find.byTooltip('New note'));
  await tester.wait();
  ...
  await tester.closeApp();
});
```

In `testWidgets` time stands still. So:

- `await tester.wait()` lets animations and loading finish. `pumpAndSettle` would wait forever for a spinner.
- `await tester.waitFor(finder)` waits until something appears.
- A request needs real time: `await tester.runAsync(() => app.container.read(ordersProvider.future))`.
- `await tester.closeApp()` at the end removes timers.

One component: `await tester.show(const PriceText(...))`, also with `brightness` and `textScale`.

Do not import `package:drift` or `core/data.dart` without `show` in a test, their `isNull` hides the one of the tests.

## What to test

Test what would be expensive or embarrassing: money, sync, rights, dates, and every bug you fix. One test that goes through a page like a user is worth more than ten that check single widgets.

## On a real phone

Tests do not see the keyboard, the camera, notifications and speed. Before a release go through the app once on an old Android phone and on an iPhone: without internet, in dark mode, with big text.
