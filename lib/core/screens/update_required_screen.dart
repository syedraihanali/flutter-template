import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app_setup.dart';
import '../config/app_version.dart';
import '../services/links.dart';
import '../ui/context_extensions.dart';
import '../widgets/page_states.dart';

/// The only page of an app that is too old for the server, see
/// `updateRequiredProvider`.
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key});

  static const String path = '/update-required';

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: EmptyView(
          icon: Icons.system_update_rounded,
          title: context.l10n.updateTitle,
          text: context.l10n.updateText,
          actionLabel: context.l10n.update,
          onAction: () => Links.openStore(
            packageId: ref.read(appVersionProvider).packageId,
            appStoreId: ref.read(appSetupProvider).info.appStoreId,
          ),
        ),
      ),
    ),
  );
}
