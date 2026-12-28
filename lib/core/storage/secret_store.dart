import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../logging/log.dart';

/// Encrypted storage for secrets: login tokens, a PIN, an encryption key.
///
/// It is slow and can fail, for example after a phone was restored from a
/// backup. A secret that cannot be read counts as missing, so the user logs in
/// again instead of seeing a crash.
abstract interface class SecretStore {
  Future<String?> read(String key);

  /// Null deletes the secret.
  Future<void> write(String key, String? value);
}

final class DeviceSecretStore implements SecretStore {
  const DeviceSecretStore();

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// On some phones the system never answers.
  static const Duration _timeout = Duration(seconds: 5);

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key).timeout(_timeout);
    } catch (error) {
      Log.w('"$key" is not readable', tag: 'secrets', error: error);
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) async {
    try {
      await _storage.write(key: key, value: value).timeout(_timeout);
    } catch (error) {
      Log.w('"$key" was not saved', tag: 'secrets', error: error);
    }
  }
}

/// Keeps the secrets in memory, for tests.
final class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

final secretStoreProvider = Provider<SecretStore>(
  (ref) => const DeviceSecretStore(),
);
