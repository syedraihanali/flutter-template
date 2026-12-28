# Notifications

## Two kinds

| Kind | Comes from | Needs |
|---|---|---|
| **local** | the phone itself, also offline and while the app is closed: reminders, a timer | nothing, it is included |
| **push** | your server: a new message, an order on its way | the module `firebase` |

## Local

```dart
final notifications = ref.read(notificationsProvider);
if (!await notifications.askPermission()) return;
await notifications.schedule(
  const AppNotification(
    id: 'water',
    title: 'Drink some water',
    link: Routes.home,             // a tap opens this page
  ),
  clock.now().at(9),
  repeat: NotificationRepeat.daily,
);
await notifications.cancel('water');
```

- **Ask when it is needed.** The phone asks the user only once. So call `askPermission()` when they switch on a reminder, never at the start.
- **The same id replaces.** Use one that can be calculated, such as `task-$id`.
- **Kinds.** A `NotificationChannel` for each topic, so the user can switch off one of them in the settings of Android. Never change its id later.
- After a restart of the phone or an update of the app they come back by themselves.
- An iPhone keeps at most 64 planned notifications. `TaskReminders` shows how to plan only the next 50.

## Exactly on time

Android may delay a notification by some minutes to save battery. That is right for reminders. For an alarm clock or a medicine:

1. Pass `isExact: true` to `schedule`.
2. Add to `AndroidManifest.xml`, one of these:
   - `<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>` only for apps whose purpose is an alarm or a calendar. Google checks that.
   - `<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>` for others. The user has to allow it in the settings.

## Reminders for your own data

Do not plan and cancel at every place that changes something. `TaskReminders` watches the database and makes the phone equal to it. So a change from another device, a deleted or a moved task is right without extra code. Copy it.

## Push

```sh
dart run tool/add_module.dart firebase
```

The steps it prints are the setup. Then:

- The permission is asked by you, `askPermission()` as above.
- After the login the app sends the id of its installation to `POST /devices`.
- Send `data: {"link": "/task/42"}` to open a page.
- While the app is open, a message is shown as a local notification.

Without Google, such as with OneSignal or your own server on iOS, write a feature like `FirebaseFeature` and replace `pushMessagesProvider`.

## Do not annoy

The app has to work without notifications. Advertising needs its own yes. Nothing private in the text, it is on the locked screen. More in [Release and store rules](release.md).
