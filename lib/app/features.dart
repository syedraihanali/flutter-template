import '../core/feature/app_feature.dart';
import '../features/auth/auth_feature.dart';
import '../features/gamification/gamification_feature.dart';
import '../features/home/home_feature.dart';
import '../features/onboarding/onboarding_feature.dart';
import '../features/settings/settings_feature.dart';
import '../features/showcase/showcase_feature.dart';
import '../features/tasks/tasks_feature.dart';

/// Everything this app can do. Remove a line to switch a feature off, or run
/// `dart run tool/remove_feature.dart <name>` to delete it.
///
/// The order is also the order of the tabs, of the cards on the start page and
/// of the parts of the settings page. Onboarding and login come first, because
/// they decide which page opens.
const List<AppFeature> appFeatures = [
  OnboardingFeature(),
  AuthFeature(),
  HomeFeature(),
  TasksFeature(),
  GamificationFeature(),
  ShowcaseFeature(),
  SettingsFeature(),
];
