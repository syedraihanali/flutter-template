import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/call_layer.dart';
import 'presentation/call_screen.dart';

final class CallsFeature extends AppFeature {
  const CallsFeature();

  @override
  String get name => 'calls';

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.call,
      (_) => const CallScreen(),
      transition: AppTransition.slideUp,
    ),
  ];

  @override
  Widget wrapApp(Widget child) => CallLayer(child: child);
}
