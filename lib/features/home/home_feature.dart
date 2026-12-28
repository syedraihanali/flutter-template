import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/feature/app_feature.dart';

final class HomeFeature extends AppFeature {
  const HomeFeature();

  @override
  String get name => 'home';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.home,
      label: (l10n) => l10n.today,
      icon: Icons.home_outlined,
      builder: (_, _) => const Placeholder(),
    ),
  ];
}
