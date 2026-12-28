import 'package:flutter/animation.dart';
import 'package:flutter/services.dart';

/// The speed and feel of every animation, so the app moves in one rhythm.
abstract final class Motion {
  /// Small things that react to a finger: a button, a switch.
  static const Duration fast = Duration(milliseconds: 160);

  /// Something appears, moves or closes.
  static const Duration medium = Duration(milliseconds: 280);

  /// Something important or big: a celebration, a counter.
  static const Duration slow = Duration(milliseconds: 600);

  /// Between two items of a list that appear one after the other.
  static const Duration stagger = Duration(milliseconds: 45);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve move = Curves.easeInOutCubic;

  /// Goes a little too far and comes back. For rewards.
  static const Curve bounce = Curves.easeOutBack;
}

/// Short vibrations. Use them for something the user did, never to get
/// attention.
abstract final class Haptics {
  /// A value changed: a picker, a slider step, a tab.
  static Future<void> tick() => HapticFeedback.selectionClick();

  /// Something was done: liked, checked, dropped.
  static Future<void> tap() => HapticFeedback.lightImpact();

  /// Something important worked.
  static Future<void> success() => HapticFeedback.mediumImpact();

  /// Something did not work.
  static Future<void> error() => HapticFeedback.heavyImpact();
}
