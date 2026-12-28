import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import '../errors/error_reporting.dart';
import '../feature/app_feature.dart';
import '../network/api_client.dart';
import '../network/auth_interceptor.dart';
import '../storage/key_value_store.dart';
import '../storage/secret_store.dart';
import '../utils/mutex.dart';
import 'auth_tokens.dart';

/// Whether somebody is logged in, and who.
@immutable
final class Session {
  const Session({this.tokens, this.isExpired = false});

  static const Session signedOut = Session();

  /// Null when nobody is logged in.
  final AuthTokens? tokens;

  /// The login ended by itself. The data is still on the device and is shown
  /// again when the same user logs in.
  final bool isExpired;

  bool get isLoggedIn => tokens != null;
  String? get userId => tokens?.userId;
}

/// The login of the user. Watch it to know if somebody is logged in:
/// `ref.watch(sessionProvider).isLoggedIn`.
///
/// After a login call `ref.read(sessionProvider.notifier).signIn(tokens)`. The
/// router then leaves the login page by itself.
final sessionProvider = NotifierProvider<SessionController, Session>(
  SessionController.new,
);

class SessionController extends Notifier<Session> implements TokenSource {
  static const String _accessKey = 'access_token';
  static const String _refreshKey = 'refresh_token';

  static const Pref<bool> _wasStarted = Pref('was_started', false);

  /// Whose data is in the database. Empty means nobody logged in yet.
  static const Pref<String> _owner = Pref('data_owner', '');
  static const String _unknownUser = '?';

  /// A login, a logout and a renewed token never happen at the same time.
  final Mutex _changes = Mutex();

  @override
  Session build() => Session.signedOut;

  /// Reads the login of the last run. Called once by `bootstrap`.
  Future<void> restore() async {
    final store = ref.read(keyValueStoreProvider);
    final secrets = ref.read(secretStoreProvider);
    // iPhones keep secrets after the app is deleted: a new installation must
    // not find the old login.
    if (!store.read(_wasStarted)) {
      await _save(null);
      await store.write(_wasStarted, true);
      return;
    }
    final [access, refresh] = await Future.wait([
      secrets.read(_accessKey),
      secrets.read(_refreshKey),
    ]);
    if (access == null) return;
    final owner = store.read(_owner);
    state = Session(
      tokens: AuthTokens(
        accessToken: access,
        refreshToken: refresh,
        userId: owner.isEmpty || owner == _unknownUser ? null : owner,
      ),
    );
  }

  /// Call it after a login or registration.
  ///
  /// Data that was created before the first login stays and is uploaded. Data of
  /// another user is deleted first.
  Future<void> signIn(AuthTokens tokens) => _changes.run(() async {
    final store = ref.read(keyValueStoreProvider);
    final owner = store.read(_owner);
    if (owner.isNotEmpty && owner != tokens.userId) await _deleteUserData();
    await store.write(_owner, tokens.userId ?? _unknownUser);
    state = Session(tokens: tokens);
    await _save(tokens);
    await _tellFeatures((feature) => feature.onLogin(ref));
  });

  /// Ends the login and deletes everything that belongs to the user from this
  /// device: tokens, database and what the features clean up in `onLogout`.
  ///
  /// Changes that were not uploaded yet are lost. Ask first, see
  /// `syncProvider`.
  Future<void> logout() => _changes.run(() async {
    ref.read(apiClientProvider).cancelAll();
    state = Session.signedOut;
    await _save(null);
    await _deleteUserData();
  });

  /// Deletes all data of the user, for apps without a login.
  Future<void> deleteAllData() => logout();

  Future<void> _deleteUserData() async {
    await _tellFeatures((feature) => feature.onLogout(ref));
    await ref.read(databaseProvider).deleteAllRows();
    await ref.read(keyValueStoreProvider).remove(_owner);
  }

  /// A plugin that never answers must not keep the user from leaving.
  static const Duration _featureTime = Duration(seconds: 5);

  Future<void> _tellFeatures(
    Future<void> Function(AppFeature feature) job,
  ) async {
    for (final feature in ref.read(featuresProvider)) {
      try {
        await job(feature).timeout(_featureTime);
      } catch (error, stackTrace) {
        // One broken feature must not keep the user logged in.
        ErrorReporting.report(error, stackTrace, reason: feature.name);
      }
    }
  }

  /// A failure only means that the user has to log in again after a restart.
  Future<void> _save(AuthTokens? tokens) async {
    final secrets = ref.read(secretStoreProvider);
    await secrets.write(_accessKey, tokens?.accessToken);
    await secrets.write(_refreshKey, tokens?.refreshToken);
  }

  // For the network layer

  @override
  String? get accessToken => state.tokens?.accessToken;

  @override
  String? get refreshToken => state.tokens?.refreshToken;

  @override
  Future<bool> renew(
    AuthTokens tokens, {
    required String usedRefreshToken,
  }) async {
    final current = state.tokens;
    // Logged out while waiting: do not bring the login back.
    if (current == null || current.refreshToken != usedRefreshToken) {
      return false;
    }
    final renewed = current.renewedBy(tokens);
    state = Session(tokens: renewed);
    await _changes.run(() async {
      if (identical(state.tokens, renewed)) await _save(renewed);
    });
    return true;
  }

  /// Keeps the data on the device, because it may contain changes that were
  /// not uploaded yet.
  @override
  Future<void> expire() async {
    if (!state.isLoggedIn) return;
    state = const Session(isExpired: true);
    await _changes.run(() async {
      if (!state.isLoggedIn) await _save(null);
    });
  }
}
