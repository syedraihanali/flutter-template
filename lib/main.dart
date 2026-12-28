import 'app/api_settings.dart';
import 'app/app_info.dart';
import 'app/brand.dart';
import 'app/database.dart';
import 'app/features.dart';
import 'core/app_setup.dart';
import 'core/bootstrap.dart';
import 'core/config/app_config.dart';

/// Everything that belongs to this app is in `lib/app/`. How it starts is in
/// `lib/core/bootstrap.dart`.
void main() => bootstrap(
  AppSetup(
    info: appInfo,
    config: AppConfig.fromEnvironment(),
    api: apiSettings,
    themes: appThemes,
    features: appFeatures,
    openDatabase: AppDatabase.open,
  ),
);
