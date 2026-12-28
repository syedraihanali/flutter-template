import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'scale.dart';

/// Empty space between two widgets, in the direction of the row, column or
/// list around it.
///
/// ```dart
/// Column(children: [title, const Gap(8), text])
/// ```
///
/// Type the number from Figma. It is scaled by itself, so no `.h` or `.w`.
class Gap extends LeafRenderObjectWidget {
  const Gap(this.size, {super.key});

  final double size;

  Axis? _listAxis(BuildContext context) {
    final direction = Scrollable.maybeOf(context)?.axisDirection;
    return direction == null ? null : axisDirectionToAxis(direction);
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGap(size.h, size.w, _listAxis(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGap).update(size.h, size.w, _listAxis(context));
}

class _RenderGap extends RenderBox {
  _RenderGap(this._height, this._width, this._listAxis);

  double _height;
  double _width;
  Axis? _listAxis;

  void update(double height, double width, Axis? listAxis) {
    if (height == _height && width == _width && listAxis == _listAxis) return;
    _height = height;
    _width = width;
    _listAxis = listAxis;
    markNeedsLayout();
  }

  Axis get _axis => switch (parent) {
    RenderFlex(:final direction) => direction,
    _ => _listAxis ?? Axis.vertical,
  };

  Size get _size => _axis == Axis.vertical ? Size(0, _height) : Size(_width, 0);

  @override
  double computeMinIntrinsicWidth(double height) => _size.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _size.width;

  @override
  double computeMinIntrinsicHeight(double width) => _size.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _size.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_size);

  @override
  void performLayout() => size = constraints.constrain(_size);
}
