import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// The shape of a liquid indicator at one instant.
///
/// Positions use the units of the control: segments for the segmented control,
/// 0 to 1 for the switch.
class TravelFrame {
  /// Creates a frame. The defaults are an indicator at rest.
  const TravelFrame({
    required this.position,
    this.stretch = 1,
    this.squash = 1,
    this.dropPosition = 0,
    this.dropScale = 0,
  });

  /// Center of the indicator.
  final double position;

  /// Horizontal scale of the indicator.
  final double stretch;

  /// Vertical scale of the indicator.
  final double squash;

  /// Center of the drop left behind.
  final double dropPosition;

  /// Radius of that drop, relative to the radius of the indicator. 0 hides it.
  final double dropScale;
}

/// When the indicator reaches its destination; it wobbles from then on.
const double travelArrival = 0.7;

double _part(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

/// The indicator going from [from] to [to], at [t] from 0 to 1.
///
/// It stretches on the way, leaves a shrinking drop behind and wobbles when it
/// lands.
TravelFrame travel(
  double from,
  double to,
  double t, {
  Curve curve = Curves.easeInOutCubic,
}) {
  if (t >= 1 || from == to) return TravelFrame(position: to);
  final double p = curve.transform(_part(t, 0, travelArrival));
  final double s = _part(t, travelArrival, 1);
  final double pull = math.sin(p.clamp(0.0, 1.0) * math.pi);
  final double wobble = 0.16 * math.sin(s * 3 * math.pi) * (1 - s);
  // A short hop stretches less than a long one.
  final double length = math.min(1, (to - from).abs());
  return TravelFrame(
    position: from + (to - from) * p,
    stretch: 1 + (0.25 * pull + wobble) * length,
    squash: 1 - (0.12 * pull + wobble * 0.5) * length,
    dropPosition: from + (to - from) * 0.15 * p,
    dropScale: 0.85 * (1 - _part(t, 0.1, 0.65)),
  );
}
