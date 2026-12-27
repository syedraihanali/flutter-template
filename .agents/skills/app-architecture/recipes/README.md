# Recipes

Ready code that needs extra packages, so it is not part of the template. Add one only when the project needs it:

1. Add its packages.
2. Copy the file to `lib/helpers/`.
3. Do its setup below.
4. Check the store rules at the end of this page.

| File | Packages |
|---|---|
| `social_auth.dart` | `flutter pub add firebase_core firebase_auth google_sign_in sign_in_with_apple crypto` |
| `notification_service.dart` | `flutter pub add firebase_core firebase_messaging flutter_local_notifications` |
| `location_service.dart` | `flutter pub add geolocator geocoding` |
| `image_service.dart` | `flutter pub add image_picker` |

Written for firebase_core 5.3, firebase_auth 7.2, firebase_messaging 17.2, flutter_local_notifications 23.2, google_sign_in 7.2, sign_in_with_apple 8.2, geolocator 14.2, geocoding 5.1 and image_picker 1.2. After a new major version read its changelog first.

## Firebase (for login and notifications)

```bash
dart pub global activate flutterfire_cli
flutterfire configure      # asks for the Firebase project, writes lib/firebase_options.dart
```

In `main()`, after `setUpErrorReporting()`:

```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

Release builds for Android need Java 21 or newer: with Java 17 the task `:firebase_core:lintVitalAnalyzeRelease` fails with `List.removeLast()`. On a Mac:

```bash
brew install openjdk@21
flutter config --jdk-dir /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home
```

This changes every Flutter project on the computer, so ask the user first. Java 21 needs Gradle 8.5 or newer. Do not use the Java inside Android Studio for all projects: it is Java 25 and needs Gradle 9.1 or newer.

## social_auth.dart

1. Firebase console > Authentication > Sign-in method: enable Google and Apple. Run `flutterfire configure` again.
2. Android: add the SHA-1 and SHA-256 of the debug key, the release key **and** the Play App Signing key to the Android app in Firebase. A missing one shows up as "cancelled" right after choosing an account.
3. iOS, `ios/Runner/Info.plist`, values from `GoogleService-Info.plist`:

```xml
<key>GIDClientID</key>
<string>CLIENT_ID</string>
<key>CFBundleURLTypes</key>
<array>
	<dict>
		<key>CFBundleURLSchemes</key>
		<array><string>REVERSED_CLIENT_ID</string></array>
	</dict>
</array>
```

4. iOS, Xcode > Runner > Signing & Capabilities: add **Sign in with Apple**.
5. Apple on Android, and deleting Apple accounts: create a Services ID and a Sign in with Apple key at developer.apple.com and enter them in Firebase under Authentication > Apple.
6. `Session.logout()`: call `SocialAuth.signOut();` after `RxResponseInt.cleanAll();`.
7. The login request is a normal `send` feature that sends `provider` and `idToken`, and saves the answer with `Session.saveFrom`.

## notification_service.dart

1. iOS, Xcode > Runner > Signing & Capabilities: add **Push Notifications**. Upload an APNs key (`.p8`) in Firebase > Project settings > Cloud Messaging.
2. `ios/Runner/Info.plist`:

```xml
<key>FirebaseMessagingInstallationIdEnabled</key>
<true/>
<key>FirebaseMessagingAutoInitEnabled</key>
<false/>
```

3. `AndroidManifest.xml`, inside `<application>`:

```xml
<meta-data android:name="firebase_messaging_installation_id_enabled" android:value="true" />
<meta-data android:name="firebase_messaging_auto_init_enabled" android:value="false" />
<meta-data android:name="com.google.firebase.messaging.default_notification_channel_id" android:value="high_importance" />
<meta-data android:name="com.google.firebase.messaging.default_notification_icon" android:resource="@drawable/ic_notification" />
```

4. Add `android/app/src/main/res/drawable/ic_notification.xml`: a white shape on a transparent background. A colored icon becomes a grey square.
5. `android/app/build.gradle.kts`, needed by flutter_local_notifications:

```kotlin
android {
    compileSdk = 37 // replaces flutter.compileSdkVersion; targetSdk stays
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

6. Make the calls listed at the top of the file. In `main()`, after `Firebase.initializeApp`:

```dart
await NotificationService.initialize(
  onRegistered: (fid) => postDeviceRxObj.postDevice(fid: fid),
  onTap: (data) {
    if (data['type'] == 'order') {
      NavigationService.navigateTo(Routes.orderScreen, data);
    }
  },
);
```

**Backend.** Firebase replaced registration tokens with installation ids (FIDs) in 2026. `getToken()` is deprecated. Send with the `fid` field (Admin SDK: Node 14.1, Java 9.10, Python 7.5, Go 4.21, .NET 3.6 or newer). An old backend may put the FID in its `token` field for now. Remove an id when sending answers `UNREGISTERED`.

## location_service.dart

1. `AndroidManifest.xml`: `<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>`. Add `ACCESS_FINE_LOCATION` only for `precise: true`, and read the store rules first.
2. `ios/Runner/Info.plist`. Say what the user gets, not "this app needs your location":

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Shows the shops near you.</string>
<key>NSLocationDefaultAccuracyReduced</key>
<true/>
```

Remove the second key for `precise: true`.

3. Build for the App Store with `BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ipa`. Without it Apple asks for a background location text the app does not need.
4. A location is personal. When it is stored in `appData`, remove it in `Session.logout()`.

## image_service.dart

`ios/Runner/Info.plist`. Apple checks both keys at upload, even when only one source is used:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Lets you choose a profile photo.</string>
<key>NSCameraUsageDescription</key>
<string>Lets you take a profile photo.</string>
```

Android needs nothing. Do not add `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` or `CAMERA`.

## Store rules

Checked on December 28, 2026. Read the linked pages again before a release: they change several times a year.

**Permissions, both stores**

- Ask when the user taps the feature, not at startup. Ask only for what that feature needs.
- A "no" is final: the app keeps working and offers another way, such as typing an address.
- **Opening Settings is allowed, but only the page of this app and only after a tap** on a button like "Open Settings". Never open it by itself after a "no", never write "please allow", and never use `App-Prefs:` or `prefs:` links.
- Apple: a page that explains the request has **one** button, "Continue" or "Next", that opens the system question. No "Allow", no "Not now", no close button.

**Accounts**

- Apple 4.8: an app with Google login on iOS must also offer a private option such as Sign in with Apple. Show the Apple button next to Google and no smaller.
- Apple 5.1.1(v) and Google Play: an app where users create an account needs a **Delete account** button inside the app. Google Play also needs a web page for it. Deleting must revoke the Apple token; `SocialAuth.deleteAccount` does.
- Apple 5.1.1(v): do not force a login for features that work without one.
- A link to the privacy policy inside the app and in both stores.

**Notifications** (Apple 4.5.4)

- The app must work without them.
- Advertising needs its own yes from the user inside the app, and a switch to turn it off.
- No private data in the text.

**Location on Google Play**

- Prefer `ACCESS_COARSE_LOCATION`. Every app with `ACCESS_FINE_LOCATION` must explain it in a Play Console form, and must comply by **January 27, 2027**.
- Apps that target Android 17 (API 37) must use the Android location button for a one-time precise position. This template targets API 36.
- Background location needs a separate approval with a video. No recipe here uses it.

**Other**

- Google Play needs target API 36 or newer since August 31, 2026. Flutter 3.50 uses 36.
- An iOS app must not close itself (`exit(0)`).

Sources: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [Apple on permission requests](https://developer.apple.com/design/human-interface-guidelines/privacy), [Apple on account deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app/), [Play location](https://support.google.com/googleplay/android-developer/answer/17033915), [Play account deletion](https://support.google.com/googleplay/android-developer/answer/13327111), [Play target API](https://support.google.com/googleplay/android-developer/answer/11926878), [FCM installation ids](https://firebase.google.com/docs/cloud-messaging/migrate/tokens-to-fids).
