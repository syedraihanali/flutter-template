import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One setting: its name on the device, its type and its default value.
///
/// ```dart
/// const onboardingDone = Pref('onboarding_done', false);
/// if (store.read(onboardingDone)) ...
/// await store.write(onboardingDone, true);
/// ```
///
/// [T] is `bool`, `int`, `double`, `String` or `List<String>`. Never change the
/// [key] of an app that is in the stores: the old value would be lost.
@immutable
final class Pref<T extends Object> {
  const Pref(this.key, this.fallback);

  final String key;
  final T fallback;
}

/// Small settings that belong to the device: theme, language, "seen" flags.
///
/// Reading is instant. It is not encrypted, so tokens go into `SecretStore`.
/// Data of the user goes into the database, which is emptied at logout. These
/// settings stay.
abstract interface class KeyValueStore {
  T read<T extends Object>(Pref<T> pref);
  Future<void> write<T extends Object>(Pref<T> pref, T value);
  Future<void> remove(Pref<Object> pref);
}

/// Saves the settings with `shared_preferences`.
final class DeviceKeyValueStore implements KeyValueStore {
  DeviceKeyValueStore._(this._preferences);

  final SharedPreferencesWithCache _preferences;

  static Future<DeviceKeyValueStore> open() async => DeviceKeyValueStore._(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
  );

  @override
  T read<T extends Object>(Pref<T> pref) {
    final value = _preferences.get(pref.key);
    if (value is T) return value;
    // Lists come back as List<Object?>.
    if (value is List && pref.fallback is List<String>) {
      return value.cast<String>().toList() as T;
    }
    return pref.fallback;
  }

  @override
  Future<void> write<T extends Object>(Pref<T> pref, T value) =>
      switch (value) {
        final bool value => _preferences.setBool(pref.key, value),
        final int value => _preferences.setInt(pref.key, value),
        final double value => _preferences.setDouble(pref.key, value),
        final String value => _preferences.setString(pref.key, value),
        final List<String> value => _preferences.setStringList(pref.key, value),
        _ => throw ArgumentError('${pref.key}: ${value.runtimeType}'),
      };

  @override
  Future<void> remove(Pref<Object> pref) => _preferences.remove(pref.key);
}

/// Keeps the settings in memory, for tests.
final class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> values = {};

  @override
  T read<T extends Object>(Pref<T> pref) =>
      values[pref.key] as T? ?? pref.fallback;

  @override
  Future<void> write<T extends Object>(Pref<T> pref, T value) async =>
      values[pref.key] = value;

  @override
  Future<void> remove(Pref<Object> pref) async => values.remove(pref.key);
}

/// Opened by `bootstrap` before the first screen.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => throw StateError('keyValueStoreProvider is set in bootstrap()'),
);
