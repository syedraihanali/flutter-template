import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import '../common_widgets/custom_dialog.dart';

/// Asks before the Android back button closes the app. iPhones have no such
/// button, and Apple does not allow an app to close itself.
Future<void> showExitDialog(BuildContext context) async {
  final bool exitApp = await showConfirmDialog(
    context: context,
    title: "Do you want to exit the app?",
    confirmText: "Yes",
    cancelText: "No",
  );
  if (exitApp) SystemNavigator.pop(); // does nothing on iOS
}

/// Portrait only. Tablets may ignore it: Android 16 and iPad multitasking
/// always let the user rotate and resize.
Future<void> lockPortrait() => SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

/// Dark status bar icons, for every screen without an app bar. An AppBar picks
/// the icon color itself. For a dark screen wrap it in an AnnotatedRegion with
/// [SystemUiOverlayStyle.light].
const SystemUiOverlayStyle kStatusBarStyle = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000), // Android 15+ is always transparent
  statusBarIconBrightness: Brightness.dark, // Android
  statusBarBrightness: Brightness.light, // iOS: a light background
);

/// Closes the keyboard.
void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
