import 'dart:math';

import 'package:flutter/widgets.dart';

/// Turns the numbers of the design into sizes for the current screen.
///
/// Type the number from Figma and add an extension:
///
/// | Extension | For |
/// |---|---|
/// | `16.w` | widths and horizontal gaps |
/// | `16.h` | heights and vertical gaps |
/// | `14.sp` | text and icons |
/// | `12.r` | corners, circles and squares |
///
/// A phone that is wider than the design makes everything a little bigger. On a
/// tablet it stops at [maxScale], because there more content is better than huge
/// buttons.
abstract final class Scale {
  static Size _design = const Size(375, 812);
  static Size _screen = _design;

  /// Nothing becomes bigger than this, or smaller than [minScale].
  static const double maxScale = 1.25;
  static const double minScale = 0.8;

  static double _limited(double value) => value.clamp(minScale, maxScale);

  static double get width => _limited(_screen.width / _design.width);

  static double get height => _limited(_screen.height / _design.height);

  /// The smaller one, so a square stays a square and text never overflows.
  static double get both => min(width, height);
}

extension ScaledSize on num {
  /// Widths and horizontal gaps.
  double get w => this * Scale.width;

  /// Heights and vertical gaps.
  double get h => this * Scale.height;

  /// Text and icon sizes.
  double get sp => this * Scale.both;

  /// Corners, circles and squares.
  double get r => this * Scale.both;
}

/// Tells [Scale] how big the screen is. Sits above the whole app.
///
/// When the size changes (rotation, split screen, foldables) every widget is
/// built again. That is needed, because `16.w` cannot know that it is outdated.
class ScaleScope extends StatefulWidget {
  const ScaleScope({
    required this.designSize,
    required this.builder,
    super.key,
  });

  /// The size of the screens in Figma.
  final Size designSize;
  final WidgetBuilder builder;

  @override
  State<ScaleScope> createState() => _ScaleScopeState();
}

class _ScaleScopeState extends State<ScaleScope> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    if (screen.isEmpty) return;
    final isNew = screen != Scale._screen || widget.designSize != Scale._design;
    Scale._screen = screen;
    Scale._design = widget.designSize;
    if (isNew) (context as Element).visitChildren(_rebuild);
  }

  void _rebuild(Element element) {
    element
      ..markNeedsBuild()
      ..visitChildren(_rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
