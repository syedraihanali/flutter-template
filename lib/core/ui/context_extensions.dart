import 'package:material_ui/material_ui.dart';

import '../../gen/l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/brand_theme.dart';

extension AppContext on BuildContext {
  /// The colors of the current theme: `context.colors.primary`.
  AppPalette get colors {
    final theme = Theme.of(this);
    // Only a widget outside of the app, such as in a small test, has none.
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark(primary: theme.colorScheme.primary)
            : AppPalette.light(primary: theme.colorScheme.primary));
  }

  /// How round the corners are: `context.corners.card`.
  AppCorners get corners =>
      Theme.of(this).extension<AppCorners>() ?? const AppCorners(base: 12);

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// The texts of the app in the current language: `context.l10n.save`.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// A tablet, a foldable or a phone on its side.
  bool get isWide => MediaQuery.sizeOf(this).width >= 600;

  /// The user asked the phone to show less motion.
  bool get prefersLessMotion => MediaQuery.disableAnimationsOf(this);
}

void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
