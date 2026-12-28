import 'dart:math';

import 'package:clock/clock.dart';

/// Creates ids on the device.
///
/// A record gets its final id at once, also without internet. The server
/// stores the same id later, so nothing has to be renamed after a sync.
abstract final class Id {
  static final Random _random = Random.secure();

  /// A UUID version 7: unique everywhere, and it sorts by creation time.
  static String create() {
    var time = clock.now().millisecondsSinceEpoch;
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    for (var i = 5; i >= 0; i--) {
      bytes[i] = time % 256;
      time ~/= 256;
    }
    bytes[6] = 0x70 | (bytes[6] & 0x0f); // version 7
    bytes[8] = 0x80 | (bytes[8] & 0x3f); // variant 1
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  /// A short code that people can read out: `K7PM4X`. It has no 0, O, 1, I or
  /// L. For invitations and rooms, not for secrets.
  static String code({int length = 6}) {
    const letters = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
    return [
      for (var i = 0; i < length; i++) letters[_random.nextInt(letters.length)],
    ].join();
  }

  /// Always the same positive number for the same [text]. Notifications need a
  /// number as id, records have a text. (`hashCode` may change between runs.)
  static int number(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}
