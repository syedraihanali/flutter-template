import '../../core/ui.dart';
import 'data/social_login.dart';
import 'presentation/social_buttons.dart';

/// "Continue with Google" and "Continue with Apple" on the login page.
final class SocialLoginFeature extends AppFeature {
  const SocialLoginFeature();

  @override
  String get name => 'social_login';

  @override
  List<Widget> get loginOptions => const [SocialButtons()];

  /// The next user of this phone chooses their own account.
  @override
  Future<void> onLogout(Ref ref) => ref.read(socialLoginProvider).signOut();
}
