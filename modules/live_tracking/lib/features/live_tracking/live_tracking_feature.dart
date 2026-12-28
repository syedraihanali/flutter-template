import '../../app/routes.dart';
import '../../core/ui.dart';
import 'presentation/tracking_screen.dart';

/// Open it with `context.push(Routes.tracking(orderId))` or with a link from a
/// push message.
final class LiveTrackingFeature extends AppFeature {
  const LiveTrackingFeature();

  @override
  String get name => 'live_tracking';

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.tracking(':id'),
      (state) => TrackingScreen(id: state.pathParameters['id']!),
    ),
  ];
}
