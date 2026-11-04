import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/dimens/app_spacing.dart';

/// Empty space that follows its parent's direction: height in a [Column],
/// width in a [Row], along the scroll axis in a list. One widget instead of
/// `SizedBox(height:)` / `SizedBox(width:)`.
///
/// ```dart
/// Column(children: [title, const AppGap(16), body]);
/// Row(children: [icon, const AppGap.sm(), label]);
/// ```
///
/// Outside a Row, Column or list it is vertical; give [axis] to choose.
class AppGap extends StatelessWidget {
  const AppGap(this.extent, {super.key, this.axis});

  const AppGap.xs({super.key, this.axis}) : extent = AppSpacing.xs;
  const AppGap.sm({super.key, this.axis}) : extent = AppSpacing.sm;
  const AppGap.md({super.key, this.axis}) : extent = AppSpacing.md;
  const AppGap.lg({super.key, this.axis}) : extent = AppSpacing.lg;
  const AppGap.xl({super.key, this.axis}) : extent = AppSpacing.xl;
  const AppGap.xxl({super.key, this.axis}) : extent = AppSpacing.xxl;

  /// The size along the direction.
  final double extent;

  /// Forces a direction; null follows the parent.
  final Axis? axis;

  @override
  Widget build(BuildContext context) {
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    return _Gap(
      extent: extent,
      axis: axis,
      fallbackAxis: scrollable == null
          ? Axis.vertical
          : axisDirectionToAxis(scrollable.axisDirection),
    );
  }
}

class _Gap extends LeafRenderObjectWidget {
  const _Gap({required this.extent, this.axis, required this.fallbackAxis});

  final double extent;
  final Axis? axis;
  final Axis fallbackAxis;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGap(extent, axis, fallbackAxis);

  @override
  void updateRenderObject(BuildContext context, _RenderGap renderObject) {
    renderObject
      ..extent = extent
      ..axis = axis
      ..fallbackAxis = fallbackAxis;
  }
}

/// Reads the direction from its parent at layout time: a [RenderFlex]
/// (Row / Column / Flex) decides, otherwise the scroll axis.
class _RenderGap extends RenderBox {
  _RenderGap(this._extent, this._axis, this._fallbackAxis);

  double _extent;
  set extent(double value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsLayout();
  }

  Axis? _axis;
  set axis(Axis? value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  Axis _fallbackAxis;
  set fallbackAxis(Axis value) {
    if (value == _fallbackAxis) return;
    _fallbackAxis = value;
    markNeedsLayout();
  }

  Axis get _direction {
    if (_axis != null) return _axis!;
    final RenderObject? p = parent;
    return p is RenderFlex ? p.direction : _fallbackAxis;
  }

  Size _sizeFor(BoxConstraints constraints) => constraints.constrain(
    _direction == Axis.vertical ? Size(0, _extent) : Size(_extent, 0),
  );

  @override
  void performLayout() => size = _sizeFor(constraints);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _sizeFor(constraints);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _direction == Axis.horizontal ? _extent : 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      computeMinIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _direction == Axis.vertical ? _extent : 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);
}
