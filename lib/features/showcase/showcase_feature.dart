import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/showcase_screen.dart';

/// All colors, texts and widgets of the core on one page. Designers check the
/// look here, developers find out what already exists. It is not in the
/// production app.
final class ShowcaseFeature extends AppFeature {
  const ShowcaseFeature();

  @override
  String get name => 'showcase';

  @override
  List<RouteBase> get routes => [
    appRoute(Routes.showcase, (_) => const ShowcaseScreen()),
  ];

  @override
  String? redirect(Ref ref, GoRouterState state) =>
      state.uri.path == Routes.showcase &&
          ref.read(appSetupProvider).config.isProduction
      ? '/'
      : null;

  @override
  List<Widget> get settings => const [_ShowcaseEntry()];
}

class _ShowcaseEntry extends ConsumerWidget {
  const _ShowcaseEntry();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(appSetupProvider).config.isProduction
      ? const SizedBox.shrink()
      : SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.widgets_outlined,
              title: 'Showcase',
              text: 'Every widget of the template. Not in production.',
              onTap: () => context.push(Routes.showcase),
            ),
          ],
        );
}
