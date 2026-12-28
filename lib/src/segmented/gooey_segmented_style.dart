import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The look and motion of a `GooeySegmentedControl`.
///
/// Every value has a default, so override only what you need.
@immutable
class GooeySegmentedStyle {
  /// Creates a style.
  const GooeySegmentedStyle({
    this.color = const Color(0xFFD6246E),
    this.gradient,
    this.backgroundColor = const Color(0x24808080),
    this.activeContentColor = const Color(0xFFFFFFFF),
    this.contentColor,
    this.textStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
      decoration: TextDecoration.none,
    ),
    this.iconSize = 18,
    this.height = 48,
    this.padding = 4,
    this.segmentPadding = 16,
    this.disabledOpacity = 0.4,
    this.focusColor,
    this.glowColor = const Color(0x66D6246E),
    this.glowRadius = 6,
    this.gooeyness = 0.5,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOutCubic,
    this.enableHaptics = true,
  });

  /// Color of the indicator. Ignored when [gradient] is set.
  final Color color;

  /// Gradient of the indicator.
  final Gradient? gradient;

  /// Color of the track.
  final Color backgroundColor;

  /// Color of the label and icon over the indicator.
  final Color activeContentColor;

  /// Color of the other labels. Defaults to the ambient text color.
  final Color? contentColor;

  /// Style of the labels. It is merged over the ambient [DefaultTextStyle].
  final TextStyle textStyle;

  /// Size of the icons.
  final double iconSize;

  /// Minimum height. It grows when the text needs more room.
  final double height;

  /// Space between the edge of the track and the indicator.
  final double padding;

  /// Horizontal space around the content of a segment.
  final double segmentPadding;

  /// Opacity of a disabled control.
  final double disabledOpacity;

  /// Color of the keyboard focus ring. Defaults to [color].
  final Color? focusColor;

  /// Color of the glow.
  final Color glowColor;

  /// Blur radius of the glow. 0 disables it.
  final double glowRadius;

  /// Thickness of the liquid neck, from 0 (thin) to 1 (thick).
  final double gooeyness;

  /// Duration of the travel of the indicator.
  final Duration duration;

  /// Easing of the travel.
  final Curve curve;

  /// Whether changing the selection produces a light haptic.
  final bool enableHaptics;

  /// Returns a copy with the given values replaced.
  GooeySegmentedStyle copyWith({
    Color? color,
    Gradient? gradient,
    Color? backgroundColor,
    Color? activeContentColor,
    Color? contentColor,
    TextStyle? textStyle,
    double? iconSize,
    double? height,
    double? padding,
    double? segmentPadding,
    double? disabledOpacity,
    Color? focusColor,
    Color? glowColor,
    double? glowRadius,
    double? gooeyness,
    Duration? duration,
    Curve? curve,
    bool? enableHaptics,
  }) {
    return GooeySegmentedStyle(
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      activeContentColor: activeContentColor ?? this.activeContentColor,
      contentColor: contentColor ?? this.contentColor,
      textStyle: textStyle ?? this.textStyle,
      iconSize: iconSize ?? this.iconSize,
      height: height ?? this.height,
      padding: padding ?? this.padding,
      segmentPadding: segmentPadding ?? this.segmentPadding,
      disabledOpacity: disabledOpacity ?? this.disabledOpacity,
      focusColor: focusColor ?? this.focusColor,
      glowColor: glowColor ?? this.glowColor,
      glowRadius: glowRadius ?? this.glowRadius,
      gooeyness: gooeyness ?? this.gooeyness,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      enableHaptics: enableHaptics ?? this.enableHaptics,
    );
  }

  /// Interpolates between two styles, for animated theme changes.
  static GooeySegmentedStyle lerp(
    GooeySegmentedStyle a,
    GooeySegmentedStyle b,
    double t,
  ) {
    final GooeySegmentedStyle step = t < 0.5 ? a : b;
    return GooeySegmentedStyle(
      color: Color.lerp(a.color, b.color, t)!,
      gradient: Gradient.lerp(a.gradient, b.gradient, t),
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t)!,
      activeContentColor:
          Color.lerp(a.activeContentColor, b.activeContentColor, t)!,
      contentColor: Color.lerp(a.contentColor, b.contentColor, t),
      textStyle: TextStyle.lerp(a.textStyle, b.textStyle, t)!,
      iconSize: lerpDouble(a.iconSize, b.iconSize, t)!,
      height: lerpDouble(a.height, b.height, t)!,
      padding: lerpDouble(a.padding, b.padding, t)!,
      segmentPadding: lerpDouble(a.segmentPadding, b.segmentPadding, t)!,
      disabledOpacity: lerpDouble(a.disabledOpacity, b.disabledOpacity, t)!,
      focusColor: Color.lerp(a.focusColor, b.focusColor, t),
      glowColor: Color.lerp(a.glowColor, b.glowColor, t)!,
      glowRadius: lerpDouble(a.glowRadius, b.glowRadius, t)!,
      gooeyness: lerpDouble(a.gooeyness, b.gooeyness, t)!,
      duration: step.duration,
      curve: step.curve,
      enableHaptics: step.enableHaptics,
    );
  }

  List<Object?> get _values => <Object?>[
        color,
        gradient,
        backgroundColor,
        activeContentColor,
        contentColor,
        textStyle,
        iconSize,
        height,
        padding,
        segmentPadding,
        disabledOpacity,
        focusColor,
        glowColor,
        glowRadius,
        gooeyness,
        duration,
        curve,
        enableHaptics,
      ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GooeySegmentedStyle && listEquals(_values, other._values);

  @override
  int get hashCode => Object.hashAll(_values);
}
