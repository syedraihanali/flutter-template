import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/context_extensions.dart';
import '../widgets/page_states.dart';

/// Shown for an address the app does not know, for example from an old link.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({required this.address, super.key});

  final String address;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: EmptyView(
      icon: Icons.explore_off_outlined,
      title: context.l10n.pageNotFoundTitle,
      text: address,
      actionLabel: context.l10n.goHome,
      onAction: () => context.go('/'),
    ),
  );
}
