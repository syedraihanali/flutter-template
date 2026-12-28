import '../../../core/ui.dart';
import '../controller/analytics.dart';
import '../firebase_feature.dart';

class AnalyticsSetting extends ConsumerWidget {
  const AnalyticsSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!FirebaseFeature.isReady) return const SizedBox.shrink();
    final l10n = context.l10n;
    return SettingsGroup(
      title: l10n.firebasePrivacy,
      children: [
        SettingsSwitch(
          icon: Icons.insights_rounded,
          title: l10n.firebaseAnalytics,
          text: l10n.firebaseAnalyticsText,
          value: ref.watch(analyticsAllowedProvider),
          onChanged: (isAllowed) => ref
              .read(analyticsAllowedProvider.notifier)
              .set(isAllowed: isAllowed),
        ),
      ],
    );
  }
}
