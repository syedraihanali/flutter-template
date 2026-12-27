import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'common_widgets/waiting_widget.dart';
import 'helpers/helper_methods.dart';
import 'helpers/post_login.dart';
import 'helpers/session.dart';
import 'welcome_screen.dart';

/// First route of the app. It picks the first screen, at startup, after login
/// and after logout: both open `Routes.firstScreen`.
final class Loading extends StatefulWidget {
  const Loading({super.key});

  @override
  State<Loading> createState() => _LoadingState();
}

class _LoadingState extends State<Loading> {
  bool _isLoading = Session.isLoggedIn;

  @override
  void initState() {
    super.initState();
    if (_isLoading) _prepareUser();
  }

  Future<void> _prepareUser() async {
    try {
      await performPostLoginActions().timeout(const Duration(seconds: 10));
    } catch (error) {
      log(error.toString()); // never keep the user on the loading screen
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) showExitDialog(context);
      },
      // Pick the first screen of the project here, for example:
      // Session.isLoggedIn ? const HomeScreen() : const LoginScreen()
      child: _isLoading
          ? const Scaffold(body: WaitingWidget())
          : const WelcomeScreen(),
    );
  }
}
