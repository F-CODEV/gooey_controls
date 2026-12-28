import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'metaball.dart';

/// The outline of a pill filling [rect].
Path pillPath(Rect rect) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
  );

/// The point of the axis of [pill] that is closest to [toward].
///
/// The liquid neck of a wide pill starts here instead of at its center.
Offset pillAnchor(Rect pill, Offset toward) {
  final double half = math.max(0, (pill.width - pill.height) / 2);
  return Offset(
    toward.dx.clamp(pill.center.dx - half, pill.center.dx + half),
    pill.center.dy,
  );
}

/// The pill [head] joined to a drop, if there is one.
Path liquidPath(
  Rect head, {
  Offset drop = Offset.zero,
  double dropRadius = 0,
  double gooeyness = 0.5,
}) {
  Path path = pillPath(head);
  if (dropRadius <= 0.5) return path;
  path = Path.combine(
    PathOperation.union,
    path,
    Path()..addOval(Rect.fromCircle(center: drop, radius: dropRadius)),
  );
  final Path? neck = metaballBridge(
    pillAnchor(head, drop),
    head.height / 2,
    drop,
    dropRadius,
    spread: gooeyness.clamp(0.0, 1.0),
    // Farther than this the drop breaks free.
    maxDistance: head.height * 2.5,
  );
  if (neck == null) return path;
  return Path.combine(PathOperation.union, path, neck);
}

/// Fills [path] with its glow.
void paintLiquid(
  Canvas canvas,
  Path path, {
  required Color color,
  Gradient? gradient,
  required Color glowColor,
  required double glowRadius,
  double opacity = 1,
}) {
  if (opacity <= 0) return;
  if (glowRadius > 0) {
    canvas.drawPath(
      path.shift(const Offset(0, 2)),
      Paint()
        ..color = glowColor.withAlpha((glowColor.a * opacity * 255).round())
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius * 0.6),
    );
  }
  final double alpha = gradient == null ? color.a * opacity : opacity;
  canvas.drawPath(
    path,
    Paint()
      ..color = (gradient == null ? color : const Color(0xFF000000))
          .withAlpha((alpha * 255).round())
      ..shader = gradient?.createShader(path.getBounds()),
  );
}

/// Draws the keyboard focus ring around the pill [rect].
void paintFocusRing(Canvas canvas, Rect rect, Color color) {
  canvas.drawPath(
    pillPath(rect.inflate(2)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color,
  );
}
