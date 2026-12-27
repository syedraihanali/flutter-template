/// Runs on the loading screen every time a logged-in user enters the app: at
/// startup and after login, because both open `Routes.firstScreen`.
///
/// Only load what decides which screen comes first, such as a profile that is
/// not complete yet. The user waits for it, 10 seconds at most. Everything
/// else is loaded by the screen that shows it.
///
/// Rx methods return false when they fail, they do not throw: check the result
/// if the next request needs it.
Future<void> performPostLoginActions() async {
  // await getProfileRxObj.fetchProfile();
}
