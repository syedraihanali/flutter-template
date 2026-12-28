import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/dates.dart';
import 'app_lifecycle.dart';

/// The start of the current day. Watch it for everything that says "today".
///
/// It changes when the user comes back to the app on another day. Without it a
/// list that was built yesterday would still show yesterday's tasks.
final todayProvider = NotifierProvider<TodayController, DateTime>(
  TodayController.new,
);

class TodayController extends Notifier<DateTime> {
  @override
  DateTime build() {
    ref.listen(appLifecycleProvider, (_, lifecycle) {
      if (lifecycle == AppLifecycleState.resumed) state = _today;
    });
    return _today;
  }

  DateTime get _today => clock.now().dayStart;
}
