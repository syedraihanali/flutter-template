/// Shown on the start screen and in the app switcher.
/// The new-project skill replaces it when the template is renamed.
const String kAppName = 'Flutter Template';

// Keys of the encrypted `secureData`, only used by Session
const String kKeyAccessToken = 'access_token';
const String kKeyRefreshToken = 'refresh_token';

// Storage keys, always used with `appData` from helpers/di.dart

/// False once the app has been opened. Session.load() uses it.
const String kKeyfirstTime = 'first';
const String kKeyUser = 'user';
const String kKeyUserID = 'user_id';

const String kKeyLanguage = 'language';
const String kKeyLanguageCode = 'language_code';
const String kKeyCountryCode = 'country_code';

const String kKeySelectedLocation = 'selected_location';
const String kKeySelectedLat = 'selected_lat';
const String kKeySelectedLng = 'selected_lng';

const String kKeyDeviceID = 'device_id';
const String kKeyFCMToken = 'firebase_token';
