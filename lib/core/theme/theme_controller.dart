import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app_setup.dart';
import '../storage/key_value_store.dart';
import 'brand_theme.dart';

/// The look the user chose.
@immutable
final class ThemeSettings {
  const ThemeSettings({required this.mode, required this.brand});

  /// Light, dark, or whatever the phone uses.
  final ThemeMode mode;
  final BrandTheme brand;
}

/// Changes the look of the running app and remembers it:
///
/// ```dart
/// ref.read(themeProvider.notifier).setMode(ThemeMode.dark);
/// ```
final themeProvider = NotifierProvider<ThemeController, ThemeSettings>(
  ThemeController.new,
);

class ThemeController extends Notifier<ThemeSettings> {
  static const Pref<String> _mode = Pref('theme_mode', '');
  static const Pref<String> _brand = Pref('theme_brand', '');

  List<BrandTheme> get brands => ref.read(appSetupProvider).themes;

  @override
  ThemeSettings build() {
    final setup = ref.watch(appSetupProvider);
    final store = ref.watch(keyValueStoreProvider);
    final mode = store.read(_mode);
    final brand = store.read(_brand);
    return ThemeSettings(
      mode: ThemeMode.values.firstWhere(
        (value) => value.name == mode,
        orElse: () => setup.themeMode,
      ),
      // A look that was removed from the app falls back to the first one.
      brand: setup.themes.firstWhere(
        (value) => value.id == brand,
        orElse: () => setup.themes.first,
      ),
    );
  }

  Future<void> setMode(ThemeMode mode) {
    state = ThemeSettings(mode: mode, brand: state.brand);
    return ref.read(keyValueStoreProvider).write(_mode, mode.name);
  }

  Future<void> setBrand(BrandTheme brand) {
    state = ThemeSettings(mode: state.mode, brand: brand);
    return ref.read(keyValueStoreProvider).write(_brand, brand.id);
  }
}
