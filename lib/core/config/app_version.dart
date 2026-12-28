import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The version from `pubspec.yaml`: `1.4.0+12` is [name] 1.4.0 and [build] 12.
@immutable
final class AppVersion {
  const AppVersion({this.name = '0.0.0', this.build = 0, this.packageId = ''});

  final String name;
  final int build;

  /// The application id on Android, the bundle id on iOS.
  final String packageId;

  bool isOlderThan(String other) => compare(name, other) < 0;

  /// Negative when [a] is older than [b]. `1.10.0` is newer than `1.9.0`.
  static int compare(String a, String b) {
    List<int> numbers(String version) => [
      for (final part in version.split(RegExp('[-+]')).first.split('.'))
        int.tryParse(part) ?? 0,
    ];
    final left = numbers(a);
    final right = numbers(b);
    for (var i = 0; i < left.length || i < right.length; i++) {
      final difference =
          (i < left.length ? left[i] : 0) - (i < right.length ? right[i] : 0);
      if (difference != 0) return difference;
    }
    return 0;
  }

  @override
  String toString() => '$name ($build)';
}

/// Read by `bootstrap` before the first screen.
final appVersionProvider = Provider<AppVersion>((ref) => const AppVersion());

/// Whether the server refuses this version of the app. It says so with the
/// status 426 (Upgrade Required). The app then only shows the update page.
final updateRequiredProvider = NotifierProvider<UpdateRequired, bool>(
  UpdateRequired.new,
);

class UpdateRequired extends Notifier<bool> {
  @override
  bool build() => false;

  void require() => state = true;
}
