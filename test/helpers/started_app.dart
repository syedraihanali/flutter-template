import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:template_flutter/core/config/app_config.dart';
import 'package:template_flutter/core/storage/key_value_store.dart';

import 'fake_server.dart';
import 'test_app.dart';

/// The app of somebody who has already seen the first pages.
TestApp startedApp({
  FakeServer? server,
  AppConfig? config,
  List<Override> overrides = const [],
}) => TestApp(
  server: server,
  config: config,
  overrides: overrides,
  store: MemoryKeyValueStore()..values['onboarding_done'] = true,
);
