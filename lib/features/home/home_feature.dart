import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/home_screen.dart';

/// The start page. It shows the `homeCards` of all features.
final class HomeFeature extends AppFeature {
  const HomeFeature();

  @override
  String get name => 'home';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.home,
      label: (l10n) => l10n.homeTab,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      builder: (_, _) => const HomeScreen(),
    ),
  ];
}
