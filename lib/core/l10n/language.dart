import 'dart:ui';

import 'package:flutter/widgets.dart' show basicLocaleListResolution;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../gen/l10n/app_localizations.dart';
import '../storage/key_value_store.dart';

/// The language the user chose, or null for the language of the phone.
///
/// ```dart
/// ref.read(localeProvider.notifier).setLocale(const Locale('de'));
/// ```
final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale?> {
  static const Pref<String> _language = Pref('language', '');

  @override
  Locale? build() {
    final tag = ref.watch(keyValueStoreProvider).read(_language);
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.toLanguageTag() == tag) return locale;
    }
    return null;
  }

  Future<void> setLocale(Locale? locale) {
    state = locale;
    return ref
        .read(keyValueStoreProvider)
        .write(_language, locale?.toLanguageTag() ?? '');
  }
}

/// The language of the app that fits best to the settings of the phone.
final systemLocaleProvider = Provider<Locale>(
  (ref) => basicLocaleListResolution(
    PlatformDispatcher.instance.locales,
    AppLocalizations.supportedLocales,
  ),
);

/// The language the app is shown in, such as `en` or `pt-BR`.
final languageTagProvider = Provider<String>((ref) {
  final Locale locale =
      ref.watch(localeProvider) ?? ref.watch(systemLocaleProvider);
  return locale.toLanguageTag();
});

/// The name of a language in that language, as people look for it in a list.
String languageName(Locale locale) =>
    const {
      'ar': 'العربية',
      'bn': 'বাংলা',
      'cs': 'Čeština',
      'da': 'Dansk',
      'de': 'Deutsch',
      'el': 'Ελληνικά',
      'en': 'English',
      'es': 'Español',
      'fa': 'فارسی',
      'fi': 'Suomi',
      'fr': 'Français',
      'he': 'עברית',
      'hi': 'हिन्दी',
      'hu': 'Magyar',
      'id': 'Bahasa Indonesia',
      'it': 'Italiano',
      'ja': '日本語',
      'ko': '한국어',
      'ms': 'Bahasa Melayu',
      'nl': 'Nederlands',
      'no': 'Norsk',
      'pl': 'Polski',
      'pt': 'Português',
      'ro': 'Română',
      'ru': 'Русский',
      'sv': 'Svenska',
      'th': 'ไทย',
      'tr': 'Türkçe',
      'uk': 'Українська',
      'ur': 'اردو',
      'vi': 'Tiếng Việt',
      'zh': '中文',
    }[locale.languageCode] ??
    locale.toLanguageTag();
