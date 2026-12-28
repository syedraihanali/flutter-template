import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_text.dart';
import 'brand_theme.dart';

/// Turns a [BrandTheme] into the theme of every Material widget.
///
/// So a plain `Switch`, `TextField` or date picker already looks right in light
/// and dark mode. Change something for the whole app here or in
/// `lib/app/brand.dart`, never on one screen.
abstract final class AppTheme {
  static ThemeData build(BrandTheme brand, Brightness brightness) {
    final colors = brand.palette(brightness);
    final corners = AppCorners(
      base: brand.corners,
      hasPillButtons: brand.hasPillButtons,
    );
    final scheme = _scheme(colors);
    final texts = _texts(colors, brand.fontFamily);
    final buttonShape = RoundedRectangleBorder(borderRadius: corners.button);
    const buttonSize = Size(64, 48);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: corners.input,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      dividerColor: colors.border,
      disabledColor: colors.textFaint,
      hintColor: colors.textFaint,
      fontFamily: brand.fontFamily,
      textTheme: texts,
      extensions: [colors, corners, ...?brand.extensions?.call(brightness)],
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: texts.titleLarge,
        systemOverlayStyle: overlayStyle(colors),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: corners.card,
          side: BorderSide(color: colors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: texts.labelLarge,
          disabledBackgroundColor: colors.surfaceMuted,
          disabledForegroundColor: colors.textFaint,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.text,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: colors.border),
          textStyle: texts.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          shape: buttonShape,
          textStyle: texts.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: texts.bodyMedium?.colored(colors.textFaint),
        labelStyle: texts.bodyMedium?.colored(colors.textMuted),
        errorStyle: texts.bodySmall?.colored(colors.danger),
        errorMaxLines: 3,
        prefixIconColor: colors.textMuted,
        suffixIconColor: colors.textMuted,
        border: inputBorder(colors.border),
        enabledBorder: inputBorder(colors.border),
        disabledBorder: inputBorder(colors.surfaceMuted),
        focusedBorder: inputBorder(colors.primary, 1.5),
        errorBorder: inputBorder(colors.danger),
        focusedErrorBorder: inputBorder(colors.danger, 1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceMuted,
        selectedColor: colors.soft(colors.primary),
        checkmarkColor: colors.primary,
        labelStyle: texts.labelMedium?.colored(colors.text),
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: corners.sheet),
        titleTextStyle: texts.titleLarge,
        contentTextStyle: texts.bodyMedium?.colored(colors.textMuted),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colors.border,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: corners.sheet.topLeft),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.soft(colors.primary),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? texts.labelMedium?.colored(colors.primary)
              : texts.labelMedium?.w500.colored(colors.textMuted),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.textMuted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.soft(colors.primary),
        selectedIconTheme: IconThemeData(color: colors.primary),
        unselectedIconTheme: IconThemeData(color: colors.textMuted),
        selectedLabelTextStyle: texts.labelMedium?.colored(colors.primary),
        unselectedLabelTextStyle: texts.labelMedium?.w500.colored(
          colors.textMuted,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.primary,
        unselectedLabelColor: colors.textMuted,
        indicatorColor: colors.primary,
        dividerColor: colors.border,
        labelStyle: texts.labelLarge,
        unselectedLabelStyle: texts.labelLarge?.w500,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.textMuted,
        titleTextStyle: texts.bodyLarge,
        subtitleTextStyle: texts.bodySmall?.colored(colors.textMuted),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: corners.card,
          side: BorderSide(color: colors.border),
        ),
        textStyle: texts.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceMuted,
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: corners.button),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionHandleColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: 0.25),
      ),
    );
  }

  /// The colors of the status bar and of the navigation bar of the phone.
  static SystemUiOverlayStyle overlayStyle(AppPalette colors) {
    final icons = colors.isDark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: colors.brightness, // iOS
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ColorScheme _scheme(AppPalette colors) =>
      ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: colors.brightness,
      ).copyWith(
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        primaryContainer: colors.soft(colors.primary),
        onPrimaryContainer: colors.primary,
        secondary: colors.secondary,
        onSecondary: colors.onSecondary,
        secondaryContainer: colors.soft(colors.secondary),
        onSecondaryContainer: colors.secondary,
        error: colors.danger,
        onError: colors.isDark ? colors.background : Colors.white,
        errorContainer: colors.soft(colors.danger),
        onErrorContainer: colors.danger,
        surface: colors.surface,
        onSurface: colors.text,
        onSurfaceVariant: colors.textMuted,
        surfaceContainerLowest: colors.surface,
        surfaceContainerLow: colors.surface,
        surfaceContainer: colors.surface,
        surfaceContainerHigh: colors.surface,
        surfaceContainerHighest: colors.surfaceMuted,
        surfaceTint: Colors.transparent,
        outline: colors.textFaint,
        outlineVariant: colors.border,
      );

  static TextTheme _texts(AppPalette colors, String? fontFamily) =>
      TextTheme(
        displayLarge: AppText.s40.bold,
        displayMedium: AppText.size(36).bold,
        displaySmall: AppText.display,
        headlineLarge: AppText.s28.bold,
        headlineMedium: AppText.headline,
        headlineSmall: AppText.s20.bold,
        titleLarge: AppText.title,
        titleMedium: AppText.subtitle,
        titleSmall: AppText.label,
        bodyLarge: AppText.s16.lineHeight(1.4),
        bodyMedium: AppText.body,
        bodySmall: AppText.caption,
        labelLarge: AppText.label,
        labelMedium: AppText.s12.w600,
        labelSmall: AppText.size(11).w600,
      ).apply(
        fontFamily: fontFamily,
        bodyColor: colors.text,
        displayColor: colors.text,
      );
}
