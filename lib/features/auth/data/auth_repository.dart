import '../../../core/data.dart';

/// Talks to the login part of the server. Change the paths and fields here when
/// your server is different, the pages stay the same.
///
/// `AuthTokens.find` understands the usual answers, see there.
final class AuthRepository {
  const AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async => _tokensIn(
    await _api.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    ),
  );

  Future<AuthTokens> register({
    required String name,
    required String email,
    required String password,
  }) async => _tokensIn(
    await _api.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    ),
  );

  /// The server answers the same for unknown addresses, so nobody can find out
  /// who has an account.
  Future<void> sendResetLink(String email) =>
      _api.post('/auth/forgot-password', data: {'email': email});

  /// Both stores want this in every app where users can create an account.
  Future<void> deleteAccount() => _api.delete('/auth/account');

  static AuthTokens _tokensIn(Json json) =>
      AuthTokens.find(json) ??
      (throw const Failure(FailureType.badData, cause: 'No token in answer'));
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
