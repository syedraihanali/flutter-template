import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../gen/l10n/app_localizations.dart';
import 'app_setup.dart';
import 'feature/app_feature.dart';
import 'l10n/language.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'ui/context_extensions.dart';
import 'ui/scale.dart';

/// The root of all widgets: theme, language and pages.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(appSetupProvider);
    final theme = ref.watch(themeProvider);
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    return ScaleScope(
      designSize: setup.designSize,
      builder: (context) => MaterialApp.router(
        title: setup.info.name,
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: AppTheme.build(theme.brand, Brightness.light),
        darkTheme: AppTheme.build(theme.brand, Brightness.dark),
        themeMode: theme.mode,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => _Frame(child: child!),
      ),
    );
  }
}

/// What lies around every page.
class _Frame extends ConsumerWidget {
  const _Frame({required this.child});

  final Widget child;

  /// Bigger text is good for many people. Above this, normal layouts break.
  static const double _maxTextScale = 1.6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var app = child;
    for (final feature in ref.watch(featuresProvider).reversed) {
      app = feature.wrapApp(app);
    }

    // Shows testers that this build talks to a test server.
    final config = ref.watch(appSetupProvider).config;
    if (config.hasServer && !config.isProduction) {
      app = Banner(
        message: config.environment.name.toUpperCase(),
        location: BannerLocation.topEnd,
        color: context.colors.danger,
        child: app,
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(context.colors),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _maxTextScale,
        child: app,
      ),
    );
  }
}
