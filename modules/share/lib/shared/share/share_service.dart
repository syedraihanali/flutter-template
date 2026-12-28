import 'dart:ui' show Rect;

import 'package:flutter/widgets.dart' show BuildContext, Offset, RenderBox;
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/core.dart';

/// Opens the share sheet of the phone.
abstract final class Share {
  /// [context] is the button. An iPad shows the sheet next to it, and fails
  /// without it.
  static Future<bool> text(
    BuildContext context,
    String text, {
    String? subject,
  }) => _share(
    ShareParams(
      text: text,
      subject: subject,
      sharePositionOrigin: _placeOf(context),
    ),
  );

  /// [paths] are files on the device.
  static Future<bool> files(
    BuildContext context,
    List<String> paths, {
    String? text,
  }) => _share(
    ShareParams(
      files: [for (final path in paths) XFile(path)],
      text: text,
      sharePositionOrigin: _placeOf(context),
    ),
  );

  /// True when the user really shared it, as far as the phone tells.
  static Future<bool> _share(ShareParams params) async {
    final result = await SharePlus.instance.share(params);
    return result.status != ShareResultStatus.dismissed;
  }

  static Rect? _placeOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }
}

final reviewProvider = Provider<ReviewPrompt>(
  (ref) => ReviewPrompt(ref.watch(keyValueStoreProvider)),
);

/// Asks for stars in the store, but only people who like the app and not too
/// often. The stores show the question at most a few times a year anyway.
final class ReviewPrompt {
  ReviewPrompt(this._store, {this._show = _showSystemPrompt});

  static const Pref<int> _count = Pref('review_good_moments', 0);
  static const Pref<int> _last = Pref('review_last_asked', 0);

  /// So many good moments have to happen first.
  static const int momentsNeeded = 5;
  static const Duration pause = Duration(days: 90);

  final KeyValueStore _store;
  final Future<void> Function() _show;

  /// Call it after a good moment, never after an error and never from a button:
  /// the stores do not promise that anything appears. Returns whether it asked.
  Future<bool> ask() async {
    final count = _store.read(_count) + 1;
    await _store.write(_count, count);
    final last = DateTime.fromMillisecondsSinceEpoch(_store.read(_last));
    if (count < momentsNeeded || clock.now().difference(last) < pause) {
      return false;
    }
    await _store.write(_count, 0);
    await _store.write(_last, clock.now().millisecondsSinceEpoch);
    await _show();
    return true;
  }

  static Future<void> _showSystemPrompt() async {
    final review = InAppReview.instance;
    if (await review.isAvailable()) await review.requestReview();
  }
}
