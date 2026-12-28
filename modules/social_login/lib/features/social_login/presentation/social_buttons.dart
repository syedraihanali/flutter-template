import 'package:flutter/foundation.dart';

import '../../../core/ui.dart';
import '../data/social_login.dart';

class SocialButtons extends ConsumerWidget {
  const SocialButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Apple on Android needs a web page of your own, so it is left out there.
    final hasApple = defaultTargetPlatform == TargetPlatform.iOS;

    Future<void> login(SocialProvider provider) async {
      final session = ref.read(sessionProvider.notifier);
      final tokens = await ref.read(socialLoginProvider).login(provider);
      if (tokens != null) await session.signIn(tokens);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        children: [
          if (hasApple) ...[
            AppButton(
              label: l10n.socialLoginApple,
              icon: Icons.apple,
              style: AppButtonStyle.outlined,
              onPressed: () => login(SocialProvider.apple),
            ),
            const Gap(10),
          ],
          AppButton(
            label: l10n.socialLoginGoogle,
            icon: Icons.g_mobiledata_rounded,
            style: AppButtonStyle.outlined,
            onPressed: () => login(SocialProvider.google),
          ),
        ],
      ),
    );
  }
}
