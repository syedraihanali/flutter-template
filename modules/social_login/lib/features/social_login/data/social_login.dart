import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/data.dart';

enum SocialProvider { google, apple }

final socialLoginProvider = Provider<SocialLogin>(
  (ref) => SocialLogin(ref.watch(apiClientProvider)),
);

/// Gets a token from Google or Apple and exchanges it for a login of our own
/// server.
final class SocialLogin {
  SocialLogin(this._api);

  /// The id of the client of type "Web". The server is the one who reads the
  /// token, so the token has to be made for it.
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  final ApiClient _api;

  /// google_sign_in must be initialized exactly once.
  static Future<void>? _googleReady;

  /// Null when the user closed the window of Google or Apple.
  Future<AuthTokens?> login(SocialProvider provider) async {
    final proof = await switch (provider) {
      SocialProvider.google => _google(),
      SocialProvider.apple => _apple(),
    };
    if (proof == null) return null;
    final json = await _api.post(
      '/auth/social',
      data: {'provider': provider.name, ...proof},
    );
    return AuthTokens.find(json) ??
        (throw const Failure(FailureType.badData, cause: 'No token'));
  }

  Future<void> signOut() async {
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
  }

  static Future<Json?> _google() async {
    try {
      await (_googleReady ??= GoogleSignIn.instance.initialize(
        serverClientId: _serverClientId.orNull,
      ));
      final account = await GoogleSignIn.instance.authenticate();
      return {
        'id_token': account.authentication.idToken,
        'name': account.displayName,
      };
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw Failure(FailureType.unknown, cause: error);
    }
  }

  static Future<Json?> _apple() async {
    // Proves to the server that the token was made for this login.
    final nonce = generateNonce();
    try {
      final account = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(nonce)).toString(),
      );
      // Apple sends the name only at the very first login. The server has to
      // store it then.
      final name = [
        account.givenName,
        account.familyName,
      ].nonNulls.join(' ').orNull;
      return {
        'id_token': account.identityToken,
        'authorization_code': account.authorizationCode,
        'nonce': nonce,
        'name': name,
      };
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) return null;
      throw Failure(FailureType.unknown, cause: error);
    }
  }
}
