import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';

import '../../../core/core.dart';

/// Whether the user allows statistics. Off until they switch it on, because
/// the law in many countries wants a clear yes.
final analyticsAllowedProvider =
    NotifierProvider<AnalyticsAllowedController, bool>(
      AnalyticsAllowedController.new,
    );

class AnalyticsAllowedController extends Notifier<bool> {
  static const Pref<bool> _allowed = Pref('analytics_allowed', false);

  @override
  bool build() => ref.watch(keyValueStoreProvider).read(_allowed);

  Future<void> set({required bool isAllowed}) {
    state = isAllowed;
    return ref.read(keyValueStoreProvider).write(_allowed, isAllowed);
  }
}

/// Counts every `AppEvent` and every page. Nothing else in the app has to know
/// that somebody counts.
final analyticsProvider = Provider<void>((ref) {
  final analytics = FirebaseAnalytics.instance;
  final isAllowed = ref.watch(analyticsAllowedProvider);
  unawaited(analytics.setAnalyticsCollectionEnabled(isAllowed));
  if (!isAllowed) return;

  final events = ref
      .watch(eventsProvider)
      .stream
      .listen(
        (event) => unawaited(
          analytics.logEvent(
            name: event.name,
            parameters: {
              // Ids would tell too much and are of no use here.
              for (final MapEntry(:key, :value) in event.data.entries)
                if (key != 'id') key: value is num ? value : '$value',
            },
          ),
        ),
      );
  ref.onDispose(events.cancel);

  final router = ref.watch(routerProvider);
  String? last;
  void countPage() {
    // The pattern `/task/:id`, never the real address with an id in it.
    final page = router.routerDelegate.currentConfiguration.fullPath;
    if (page == last || page.isEmpty) return;
    last = page;
    unawaited(analytics.logScreenView(screenName: page));
  }

  router.routerDelegate.addListener(countPage);
  ref.onDispose(() => router.routerDelegate.removeListener(countPage));
  countPage();
});
