import 'package:drift/drift.dart' show GeneratedDatabase;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'config/app_config.dart';
import 'feature/app_feature.dart';
import 'network/api_settings.dart';
import 'theme/brand_theme.dart';

/// Everything that makes this app different from another one.
///
/// `lib/main.dart` fills it with the files in `lib/app/`. The code in
/// `lib/core/` only reads it, so the core can be replaced by a newer version of
/// the template without touching the app.
final class AppSetup {
  const AppSetup({
    required this.info,
    required this.themes,
    required this.features,
    required this.openDatabase,
    this.config = const AppConfig(),
    this.api = const ApiSettings(),
    this.themeMode = ThemeMode.system,
    this.designSize = const Size(375, 812),
    this.orientations = const [DeviceOrientation.portraitUp],
    this.startupSteps = const [],
    this.overrides = const [],
  });

  final AppInfo info;
  final AppConfig config;
  final ApiSettings api;

  /// The looks the user can choose from. The first one is the default.
  final List<BrandTheme> themes;

  /// Used until the user chooses light or dark.
  final ThemeMode themeMode;

  final List<AppFeature> features;
  final GeneratedDatabase Function() openDatabase;

  /// The size of the screens in Figma.
  final Size designSize;

  /// Android ignores this on tablets and foldables, so a page has to look fine
  /// in every shape.
  final List<DeviceOrientation> orientations;

  /// Extra work before the first page, such as starting Firebase.
  final List<StartupStep> startupSteps;

  /// Replaces parts of the core, such as the push service.
  final List<Override> overrides;
}

/// Something that has to happen before the first page.
///
/// The user looks at the splash screen until it is done, so keep it short and
/// never wait for the server. Work that can wait belongs into
/// `AppFeature.onStart`.
final class StartupStep {
  const StartupStep(
    this.name,
    this.run, {
    this.isRequired = false,
    this.timeout = const Duration(seconds: 8),
  });

  final String name;
  final Future<void> Function() run;

  /// Whether the app makes no sense without it. A failed step that is not
  /// required is only reported, and the app starts anyway.
  final bool isRequired;
  final Duration timeout;
}

final appSetupProvider = Provider<AppSetup>(
  (ref) => throw StateError('appSetupProvider is set in bootstrap()'),
);
