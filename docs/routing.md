# Pages

The template uses [go_router](https://pub.dev/packages/go_router). Every page has an address, so a notification, a link or a test can open it.

## A new page

**1.** Its address in [lib/app/routes.dart](../lib/app/routes.dart):

```dart
static String note(String id) => '/note/$id';
```

**2.** The page in the feature:

```dart
@override
List<RouteBase> get routes => [
  appRoute(
    Routes.note(':id'),
    (state) => NoteScreen(id: state.pathParameters['id']!),
    transition: AppTransition.slideUp, // optional
  ),
];
```

**3.** Open it:

```dart
context.push(Routes.note(note.id)); // on top, with a way back
context.go(Routes.home);            // instead of what is open
context.pop(result);                // back
```

Pass the id and not the object. Then the page also works from a link and always shows the newest data.

## Tabs

A feature adds a tab with `tabs`. The app shows a bar at the bottom on a phone and a rail at the side on a tablet. Every tab keeps its pages and its scroll position. With one tab there is no bar. More than five are too many for a phone.

The order is the one of the features in `lib/app/features.dart`. `/` always leads to the first tab.

## Who may open a page

`redirect` of a feature runs before every page. It returns another address, or null:

```dart
@override
String? redirect(Ref ref, GoRouterState state) =>
    state.uri.path == Routes.admin && !ref.read(isAdminProvider)
    ? Routes.home
    : null;

@override
List<ProviderListenable<Object?>> get redirectTriggers => [isAdminProvider];
```

The login works like this. After it the user gets to the page they wanted. The server has to check the rights as well, the app only hides.

## Links from outside

`openLink(ref, '/note/42')` opens an address that came from a push message or a QR code. Strange ones are ignored.

For links that open the app from a website or a mail:

- **Android:** add to the activity in `AndroidManifest.xml`

  ```xml
  <intent-filter android:autoVerify="true">
      <action android:name="android.intent.action.VIEW"/>
      <category android:name="android.intent.category.DEFAULT"/>
      <category android:name="android.intent.category.BROWSABLE"/>
      <data android:scheme="https" android:host="example.com"/>
  </intent-filter>
  ```

  and put `https://example.com/.well-known/assetlinks.json` online. `dart run tool/build_release.dart --sha` shows the fingerprint for it.
- **iOS:** Xcode > Signing & Capabilities > Associated Domains: `applinks:example.com`, and `https://example.com/.well-known/apple-app-site-association`.

The path of the link has to be a path of the app.

## Forms

`LeaveGuard(hasChanges: ..., child: ...)` asks before a page with unsaved changes is closed. It works with the back button, the back gesture and the arrow.
