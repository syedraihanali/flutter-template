import 'dart:developer';
import '../common_widgets/custom_toast.dart';
import '../constants/app_constants.dart';
import '../networks/dio/dio.dart';
import '../networks/rx_base.dart';
import 'all_routes.dart';
import 'di.dart';
import 'navigation_service.dart';

/// The login of the user. Every request sends [accessToken] by itself.
///
/// The tokens are kept in memory and, encrypted, in [secureData].
final class Session {
  Session._();

  static String? _accessToken;
  static String? _refreshToken;

  static bool get isLoggedIn => _accessToken != null;
  static String? get accessToken => _accessToken;
  static String? get refreshToken => _refreshToken;

  /// Called once in main(), before the first screen.
  static Future<void> load() async {
    // iPhones keep secure data after the app is deleted: a new installation
    // must not find the old login.
    if (appData.read(kKeyfirstTime) != false) {
      await _store({kKeyAccessToken: null, kKeyRefreshToken: null});
      await appData.write(kKeyfirstTime, false);
    }
    try {
      final List<String?> tokens = await Future.wait([
        secureData.read(key: kKeyAccessToken),
        secureData.read(key: kKeyRefreshToken),
      ]).timeout(const Duration(seconds: 5));
      _accessToken = tokens[0];
      _refreshToken = tokens[1];
    } catch (error) {
      log("Session.load: $error"); // not readable: the user logs in again
      _accessToken = _refreshToken = null;
    }
  }

  /// Call after login. Keeps the current refresh token if none is given.
  static Future<void> save({
    required String accessToken,
    String? refreshToken,
  }) {
    _accessToken = accessToken;
    _refreshToken = refreshToken ?? _refreshToken;
    return _store({
      kKeyAccessToken: accessToken,
      if (refreshToken != null) kKeyRefreshToken: refreshToken,
    });
  }

  /// Saves the tokens of a login or refresh response. Finds `access_token`,
  /// `accessToken` or `token`, and `refresh_token` or `refreshToken`, at the
  /// top or inside `data` or `tokens`. False when there is no access token.
  static Future<bool> saveFrom(dynamic response) async {
    final String? access =
        _find(response, const ["access_token", "accessToken", "token"]);
    if (access == null) return false;
    await save(
      accessToken: access,
      refreshToken: _find(response, const ["refresh_token", "refreshToken"]),
    );
    return true;
  }

  static String? _find(dynamic map, List<String> names) {
    if (map is! Map) return null;
    for (final String name in names) {
      final dynamic value = map[name];
      if (value is String && value.isNotEmpty) return value;
    }
    return _find(map["tokens"], names) ?? _find(map["data"], names);
  }

  static Future<void> _lastWrite = Future.value();

  /// Writes one after the other, so a logout can never be overtaken by an
  /// older save. A null value deletes the key. A failure only means that the
  /// user has to log in again after a restart.
  static Future<void> _store(Map<String, String?> values) =>
      _lastWrite = _lastWrite.then((_) async {
        for (final MapEntry<String, String?> entry in values.entries) {
          try {
            await secureData
                .write(key: entry.key, value: entry.value)
                .timeout(const Duration(seconds: 5));
          } catch (error) {
            log("Session: ${entry.key} was not saved: $error");
          }
        }
      });

  /// Ends the login: stops running requests, deletes the tokens and the user,
  /// clears all Rx data, then opens the first screen and closes all others.
  ///
  /// Runs by itself when the login expires. Call it for a logout button.
  static Future<void> logout({String? message}) async {
    _accessToken = _refreshToken = null;
    final Future<void> deleted = Future.wait([
      _store({kKeyAccessToken: null, kKeyRefreshToken: null}),
      for (final String key in const [kKeyUser, kKeyUserID])
        appData.remove(key),
    ]);
    DioSingleton.instance.cancelAll();
    RxResponseInt.cleanAll();

    if (NavigationService.context != null) {
      // Not awaited: it only completes when the new screen is closed.
      NavigationService.navigateToUntilReplacement(Routes.firstScreen);
      if (message != null) customToastMessage("Logged out", message);
    }
    await deleted;
  }
}
