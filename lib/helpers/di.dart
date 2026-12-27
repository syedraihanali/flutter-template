import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';

final locator = GetIt.instance;

/// Settings, flags and other plain data. Reads are instant.
final appData = locator.get<GetStorage>();

/// Encrypted storage for secrets only. Text only, slower, and may throw.
/// The login tokens in it belong to Session, use that instead.
const FlutterSecureStorage secureData = FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);

void diSetup() {
  locator.registerSingleton<GetStorage>(GetStorage());
}
