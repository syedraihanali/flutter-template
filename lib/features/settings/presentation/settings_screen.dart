import '../../../core/ui.dart';
import 'widget/about_settings.dart';
import 'widget/data_settings.dart';
import 'widget/look_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsTab)),
    body: PageWidth(
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          const LookSettings(),
          for (final feature in ref.watch(featuresProvider))
            ...feature.settings,
          const DataSettings(),
          const AboutSettings(),
        ],
      ),
    ),
  );
}
