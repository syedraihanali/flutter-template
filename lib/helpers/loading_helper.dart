import 'package:material_ui/material_ui.dart';
import '../common_widgets/loading_indicators.dart';
import 'navigation_service.dart';

extension Loader<T> on Future<T> {
  /// Blocks the screen with a loader until this future ends.
  Future<T> waitingForFutureWithoutBg() async {
    final NavigatorState? navigator =
        NavigationService.navigatorKey.currentState;
    if (navigator == null) return this; // the app is not on screen yet

    final DialogRoute<void> loader = DialogRoute<void>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: loadingIndicatorCircle(context: context),
      ),
    );
    navigator.push(loader);

    try {
      return await this;
    } finally {
      // Closes the loader itself, never the screen below. After a logout it is
      // already gone.
      if (loader.isActive) navigator.removeRoute(loader);
    }
  }
}
