/// Everything of the core that has nothing to do with widgets or tables.
///
/// Import it in `model/` and `controller/`. Files in `data/` import `data.dart`,
/// files in `presentation/` import `ui.dart`. Both contain this one.
library;

export 'package:clock/clock.dart' show clock;
export 'package:flutter/foundation.dart'
    show immutable, mustCallSuper, protected, visibleForTesting;
export 'package:flutter_riverpod/flutter_riverpod.dart';

export 'app_setup.dart';
export 'auth/auth_tokens.dart';
export 'auth/session.dart';
export 'config/app_config.dart';
export 'config/app_version.dart';
export 'errors/error_reporting.dart';
export 'errors/failure.dart';
export 'events/app_events.dart';
export 'l10n/language.dart' show languageTagProvider, localeProvider;
export 'logging/log.dart';
export 'network/api_client.dart';
export 'network/connectivity.dart';
export 'network/json.dart';
export 'notifications/notifications.dart' hide DeviceNotifications;
export 'realtime/live_controller.dart';
export 'routing/app_router.dart' show openLink, pagesOf, routerProvider;
export 'services/app_lifecycle.dart';
export 'services/links.dart';
export 'services/today.dart';
export 'state/cached_notifier.dart';
export 'state/paged_notifier.dart';
export 'storage/key_value_store.dart';
export 'storage/secret_store.dart';
export 'sync/sync_controller.dart';
export 'ui/messenger.dart' show Messenger, messengerProvider;
export 'utils/dates.dart';
export 'utils/geo.dart';
export 'utils/id.dart';
export 'utils/lists.dart';
export 'utils/money.dart';
export 'utils/mutex.dart';
export 'utils/numbers.dart';
export 'utils/strings.dart';
export 'utils/timing.dart';
