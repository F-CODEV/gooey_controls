import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../painting/liquid_painter.dart';
import '../painting/metaball.dart';
import 'gooey_chips_style.dart';

/// How filled one chip is.
class ChipFill {
  /// Creates a fill.
  const ChipFill(this.amount, {this.origin, this.focused = false});

  /// From 0, empty, to 1, full.
  final double amount;

  /// Where the liquid grows from, relative to the chip. Its center when
  /// `null`.
  final Offset? origin;

  /// Whether the chip shows the keyboard focus ring.
  final bool focused;
}

/// A [Wrap] that paints the liquid of the chips behind them.
class GooeyWrap extends Wrap {
  /// Creates the wrap. There is one of [fills] for each child.
  const GooeyWrap({
    super.key,
    required this.fills,
    required this.style,
    required this.inset,
    required this.reducedMotion,
    super.spacing,
    super.runSpacing,
    super.children,
  });

  /// State of each chip.
  final List<ChipFill> fills;

  /// Colors and gooeyness.
  final GooeyChipsStyle style;

  /// Space above and below the visible part of a chip.
  final double inset;

  /// Whether chips fade instead of growing.
  final bool reducedMotion;

  @override
  RenderWrap createRenderObject(BuildContext context) {
    return RenderGooeyWrap(
      fills: fills,
      style: style,
      inset: inset,
      reducedMotion: reducedMotion,
      spacing: spacing,
      runSpacing: runSpacing,
      textDirection: Directionality.of(context),
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderWrap renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as RenderGooeyWrap)
      ..fills = fills
      ..style = style
      ..inset = inset
      ..reducedMotion = reducedMotion;
  }
}

/// Render object of [GooeyWrap].
class RenderGooeyWrap extends RenderWrap {
  /// Creates the render object.
  RenderGooeyWrap({
    required List<ChipFill> fills,
    required GooeyChipsStyle style,
    required double inset,
    required bool reducedMotion,
    super.spacing,
    super.runSpacing,
    super.textDirection,
  })  : _fills = fills,
        _style = style,
        _inset = inset,
        _reducedMotion = reducedMotion;

  List<ChipFill> _fills;

  /// State of each chip.
  set fills(List<ChipFill> value) {
    _fills = value;
    markNeedsPaint();
  }

  GooeyChipsStyle _style;

  /// Colors and gooeyness.
  set style(GooeyChipsStyle value) {
    if (value == _style) return;
    _style = value;
    markNeedsPaint();
  }

  double _inset;

  /// Space above and below the visible part of a chip.
  set inset(double value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsPaint();
  }

  bool _reducedMotion;

  /// Whether chips fade instead of growing.
  set reducedMotion(bool value) {
    if (value == _reducedMotion) return;
    _reducedMotion = value;
    markNeedsPaint();
  }

  /// The visible part of every chip, relative to this box.
  List<Rect> get chipRects {
    final rects = <Rect>[];
    var child = firstChild;
    while (child != null) {
      final parentData = child.parentData! as WrapParentData;
      final Rect box = parentData.offset & child.size;
      rects.add(
        Rect.fromLTRB(
          box.left,
          box.top + _inset,
          box.right,
          box.bottom - _inset,
        ),
      );
      child = parentData.nextSibling;
    }
    return rects;
  }

  // Where the liquid of a chip grows from, and the radius that fills it.
  (Offset, double) _growth(Rect rect, ChipFill fill) {
    final Offset origin = fill.origin == null
        ? rect.center
        : rect.topLeft + fill.origin! - Offset(0, _inset);
    var radius = 0.0;
    for (final Offset corner in <Offset>[
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ]) {
      radius = math.max(radius, (corner - origin).distance);
    }
    return (origin, radius);
  }

  // A circle growing from the touched point, clipped to the chip.
  Path _fillPath(Rect rect, ChipFill fill) {
    final Path pill = pillPath(rect);
    if (fill.amount >= 1) return pill;
    final (Offset origin, double radius) = _growth(rect, fill);
    return Path.combine(
      PathOperation.intersect,
      pill,
      Path()
        ..addOval(
          Rect.fromCircle(center: origin, radius: radius * fill.amount),
        ),
    );
  }

  // From 0, while the liquid has not covered the round end of the chip at
  // [cap], to 1, when the chip is full.
  double _reach(Rect rect, ChipFill fill, Offset cap) {
    if (fill.amount >= 1) return 1;
    final (Offset origin, double radius) = _growth(rect, fill);
    final double covered = (cap - origin).distance + rect.height / 2;
    if (radius <= covered) return 0;
    return ((radius * fill.amount - covered) / (radius - covered))
        .clamp(0.0, 1.0);
  }

  // The neck between two neighbours of a row. It appears once both fills reach
  // the facing ends, and thickens as they finish.
  Path? _neck(Rect a, ChipFill fillA, Rect b, ChipFill fillB) {
    if ((a.center.dy - b.center.dy).abs() > 1) return null;
    final bool aFirst = a.left < b.left;
    final Rect left = aFirst ? a : b;
    final Rect right = aFirst ? b : a;
    final Offset leftCap = Offset(left.right - left.height / 2, left.center.dy);
    final Offset rightCap =
        Offset(right.left + right.height / 2, right.center.dy);
    final double amount = math.min(
      _reach(left, aFirst ? fillA : fillB, leftCap),
      _reach(right, aFirst ? fillB : fillA, rightCap),
    );
    return metaballBridge(
      leftCap,
      left.height / 2 * amount,
      rightCap,
      right.height / 2 * amount,
      spread: _style.gooeyness.clamp(0.0, 1.0),
      maxDistance: double.infinity,
    );
  }

  /// The outline of everything liquid, or `null` when nothing is filled.
  Path? liquidOutline() {
    final List<Rect> rects = chipRects;
    Path? liquid;
    void add(Path part) {
      liquid = liquid == null
          ? part
          : Path.combine(PathOperation.union, liquid!, part);
    }

    double amount(int i) {
      final double value = _fills[i].amount.clamp(0.0, 1.0);
      // With reduced motion only full chips join the liquid shape.
      return _reducedMotion && value < 1 ? 0 : value;
    }

    for (var i = 0; i < rects.length && i < _fills.length; i++) {
      if (amount(i) <= 0) continue;
      add(_fillPath(rects[i], _fills[i]));
      if (i == 0 || amount(i - 1) <= 0) continue;
      final Path? neck =
          _neck(rects[i - 1], _fills[i - 1], rects[i], _fills[i]);
      if (neck != null) add(neck);
    }
    return liquid;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final Canvas canvas = context.canvas;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    final List<Rect> rects = chipRects;
    for (final Rect rect in rects) {
      canvas.drawPath(pillPath(rect), Paint()..color = _style.backgroundColor);
    }
    final Path? liquid = liquidOutline();
    if (liquid != null) _paint(canvas, liquid, 1);
    for (var i = 0; i < rects.length && i < _fills.length; i++) {
      final ChipFill fill = _fills[i];
      if (_reducedMotion && fill.amount > 0 && fill.amount < 1) {
        _paint(canvas, pillPath(rects[i]), fill.amount);
      }
      if (fill.focused) {
        paintFocusRing(canvas, rects[i], _style.focusColor ?? _style.color);
      }
    }
    canvas.restore();
    super.paint(context, offset);
  }

  void _paint(Canvas canvas, Path path, double opacity) {
    paintLiquid(
      canvas,
      path,
      color: _style.color,
      gradient: _style.gradient,
      glowColor: _style.glowColor,
      glowRadius: _style.glowRadius,
      opacity: opacity,
    );
  }
}
