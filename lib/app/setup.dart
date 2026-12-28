import '../core/app_setup.dart';
import '../core/config/app_config.dart';
import 'api_settings.dart';
import 'app_info.dart';
import 'brand.dart';
import 'database.dart';
import 'features.dart';

/// Puts the parts of this app together. `main()` uses it, and so does work in
/// the background, such as a push message that arrives while the app is closed.
AppSetup createSetup() => AppSetup(
  info: appInfo,
  config: AppConfig.fromEnvironment(),
  api: apiSettings,
  themes: appThemes,
  features: appFeatures,
  openDatabase: AppDatabase.open,
);
