import 'dart:convert';
import 'dart:developer';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../networks/exception_handler/failure.dart';
import 'error_message_handler.dart';
import 'session.dart';

/// What the backend needs to log the user in.
///
/// [idToken] is the Firebase token, the same kind for Google and Apple: the
/// backend checks it with the Firebase Admin SDK (`verifyIdToken`).
/// [providerToken] is the token of Google or Apple itself, for a backend that
/// checks those. It is null for Apple on Android.
///
/// Apple sends [name] only at the very first login. Save it at once.
typedef SocialUser = ({
  String provider,
  String idToken,
  String? providerToken,
  String? name,
  String? email,
});

/// Google and Apple login. Setup and store rules: recipes/README.md.
///
/// ```dart
/// final SocialUser? user = await SocialAuth.google();
/// if (user == null) return; // cancelled, or the error was already shown
/// final bool success = await postSocialLoginRxObj
///     .postSocialLogin(provider: user.provider, idToken: user.idToken)
///     .waitingForFutureWithoutBg(); // saves the tokens like postLogin
/// if (success) NavigationService.navigateToUntilReplacement(Routes.firstScreen);
/// ```
final class SocialAuth {
  SocialAuth._();

  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static Future<SocialUser?> google() => _guard(() async {
        final OAuthCredential credential = await _googleCredential();
        return _toUser(
          'google',
          await _auth.signInWithCredential(credential),
          providerToken: credential.idToken,
        );
      });

  static Future<SocialUser?> apple() => _guard(() async {
        if (!_isIOS) {
          return _toUser(
              'apple', await _auth.signInWithProvider(_appleProvider));
        }
        final ({OAuthCredential credential, String code, String? name}) apple =
            await _appleCredential();
        return _toUser(
          'apple',
          await _auth.signInWithCredential(apple.credential),
          providerToken: apple.credential.idToken,
          name: apple.name,
        );
      });

  /// Call it from Session.logout().
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _initializeGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      log("SocialAuth.signOut: $error");
    }
  }

  /// Deletes the account and logs out. Both stores require this button in
  /// every app where users can create an account.
  ///
  /// The user confirms with Google or Apple first. Then [deleteOnServer]
  /// deletes the data on the backend and returns true, for example
  /// `deleteAccountRxObj.deleteAccount`. Apple also requires the login token to
  /// be revoked, which happens here. False when it was cancelled or failed.
  static Future<bool> deleteAccount(
      Future<bool> Function() deleteOnServer) async {
    final bool? deleted = await _guard(() async {
      final User? user = _auth.currentUser;
      if (user == null) {
        throw Failure(FailureType.unauthorised, "Please log in again.");
      }

      final bool isApple =
          user.providerData.any((info) => info.providerId == 'apple.com');
      String? appleCode;
      if (!isApple) {
        await user.reauthenticateWithCredential(await _googleCredential());
      } else if (_isIOS) {
        final apple = await _appleCredential();
        appleCode = apple.code;
        await user.reauthenticateWithCredential(apple.credential);
      } else {
        final UserCredential result =
            await user.reauthenticateWithProvider(_appleProvider);
        appleCode = result.additionalUserInfo?.authorizationCode;
      }

      if (!await deleteOnServer()) return false;

      // The data is gone. A problem below must not stop the logout.
      try {
        if (appleCode != null) {
          await _auth.revokeTokenWithAuthorizationCode(appleCode);
        }
        if (!isApple) await GoogleSignIn.instance.disconnect();
        await user.delete();
      } catch (error) {
        log("SocialAuth.deleteAccount: $error");
      }
      return true;
    });
    if (deleted != true) return false;
    await Session.logout(message: "Your account was deleted.");
    return true;
  }

  // ---------------------------------------------------------------- Google

  static Future<void>? _googleReady;

  /// google_sign_in 7 must be initialized exactly once.
  static Future<void> _initializeGoogle() =>
      _googleReady ??= GoogleSignIn.instance.initialize();

  static Future<OAuthCredential> _googleCredential() async {
    await _initializeGoogle();
    final GoogleSignInAccount account =
        await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
  }

  // ----------------------------------------------------------------- Apple

  static AppleAuthProvider get _appleProvider => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  static Future<({OAuthCredential credential, String code, String? name})>
      _appleCredential() async {
    // The nonce proves that the token was made for this login.
    final String nonce = generateNonce();
    final AuthorizationCredentialAppleID apple =
        await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: sha256.convert(utf8.encode(nonce)).toString(),
    );
    final String? idToken = apple.identityToken;
    if (idToken == null) throw Failure.badData;

    final String name = [apple.givenName, apple.familyName]
        .whereType<String>()
        .join(' ')
        .trim();
    return (
      credential: AppleAuthProvider.credentialWithIDToken(
        idToken,
        nonce,
        AppleFullPersonName(
          givenName: apple.givenName,
          familyName: apple.familyName,
        ),
      ),
      code: apple.authorizationCode,
      name: name.isEmpty ? null : name,
    );
  }

  // ---------------------------------------------------------------- Shared

  static Future<SocialUser> _toUser(
    String provider,
    UserCredential result, {
    String? providerToken,
    String? name,
  }) async {
    final User user = result.user!;
    final String? idToken = await user.getIdToken();
    if (idToken == null) throw Failure.badData;
    return (
      provider: provider,
      idToken: idToken,
      providerToken: providerToken,
      name: name ?? user.displayName,
      email: user.email,
    );
  }

  /// Null when the user cancelled, which is not an error, and after any
  /// problem, which is shown. Never log the user or a token.
  static Future<T?> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      if (_isCancelled(error)) return null;
      log("SocialAuth: $error");
      ErrorMessageHandler.showErrorToast(_readable(error));
      return null;
    }
  }

  static bool _isCancelled(Object error) => switch (error) {
        GoogleSignInException(:final code) =>
          code == GoogleSignInExceptionCode.canceled,
        SignInWithAppleAuthorizationException(:final code) =>
          code == AuthorizationErrorCode.canceled,
        FirebaseAuthException(:final code) =>
          code == 'canceled' || code == 'web-context-canceled',
        _ => false,
      };

  static Object _readable(Object error) => switch (error) {
        FirebaseAuthException(code: 'account-exists-with-different-credential') =>
          Failure(FailureType.validation,
              "You already have an account with this email. Log in the way you did before."),
        FirebaseAuthException(code: 'user-mismatch') => Failure(
            FailureType.validation, "Please choose the account you are using."),
        FirebaseAuthException(code: 'network-request-failed') => Failure(
            FailureType.noInternet, "Please check your internet connection."),
        Failure() => error,
        _ => Failure(FailureType.unknown, "Login failed. Please try again."),
      };
}
