import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The look and motion of a `GooeySwitch`.
///
/// Every value has a default, so override only what you need.
@immutable
class GooeySwitchStyle {
  /// Creates a style.
  const GooeySwitchStyle({
    this.color = const Color(0xFFD6246E),
    this.gradient,
    this.backgroundColor = const Color(0x55808080),
    this.thumbColor = const Color(0xFFFFFFFF),
    this.activeContentColor = const Color(0xFFD6246E),
    this.contentColor = const Color(0xFF616161),
    this.width = 60,
    this.height = 32,
    this.thumbSize = 24,
    this.iconSize = 14,
    this.disabledOpacity = 0.4,
    this.focusColor,
    this.glowColor = const Color(0x66D6246E),
    this.glowRadius = 6,
    this.gooeyness = 0.5,
    this.duration = const Duration(milliseconds: 450),
    this.curve = Curves.easeInOutCubic,
    this.enableHaptics = true,
  });

  /// Color of the track while on. Ignored when [gradient] is set.
  final Color color;

  /// Gradient of the track while on.
  final Gradient? gradient;

  /// Color of the track while off.
  final Color backgroundColor;

  /// Color of the liquid thumb.
  final Color thumbColor;

  /// Color of the icon on the thumb while on.
  final Color activeContentColor;

  /// Color of the icon on the thumb while off.
  final Color contentColor;

  /// Width of the track.
  final double width;

  /// Height of the track. The touch target is at least 48.
  final double height;

  /// Diameter of the thumb.
  final double thumbSize;

  /// Size of the icon on the thumb.
  final double iconSize;

  /// Opacity of a disabled switch.
  final double disabledOpacity;

  /// Color of the keyboard focus ring. Defaults to [color].
  final Color? focusColor;

  /// Color of the glow of the track while on.
  final Color glowColor;

  /// Blur radius of the glow. 0 disables it.
  final double glowRadius;

  /// Thickness of the liquid neck, from 0 (thin) to 1 (thick).
  final double gooeyness;

  /// Duration of the travel of the thumb.
  final Duration duration;

  /// Easing of the travel.
  final Curve curve;

  /// Whether toggling produces a light haptic.
  final bool enableHaptics;

  /// Returns a copy with the given values replaced.
  GooeySwitchStyle copyWith({
    Color? color,
    Gradient? gradient,
    Color? backgroundColor,
    Color? thumbColor,
    Color? activeContentColor,
    Color? contentColor,
    double? width,
    double? height,
    double? thumbSize,
    double? iconSize,
    double? disabledOpacity,
    Color? focusColor,
    Color? glowColor,
    double? glowRadius,
    double? gooeyness,
    Duration? duration,
    Curve? curve,
    bool? enableHaptics,
  }) {
    return GooeySwitchStyle(
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      thumbColor: thumbColor ?? this.thumbColor,
      activeContentColor: activeContentColor ?? this.activeContentColor,
      contentColor: contentColor ?? this.contentColor,
      width: width ?? this.width,
      height: height ?? this.height,
      thumbSize: thumbSize ?? this.thumbSize,
      iconSize: iconSize ?? this.iconSize,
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
  static GooeySwitchStyle lerp(
    GooeySwitchStyle a,
    GooeySwitchStyle b,
    double t,
  ) {
    final GooeySwitchStyle step = t < 0.5 ? a : b;
    return GooeySwitchStyle(
      color: Color.lerp(a.color, b.color, t)!,
      gradient: Gradient.lerp(a.gradient, b.gradient, t),
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t)!,
      thumbColor: Color.lerp(a.thumbColor, b.thumbColor, t)!,
      activeContentColor:
          Color.lerp(a.activeContentColor, b.activeContentColor, t)!,
      contentColor: Color.lerp(a.contentColor, b.contentColor, t)!,
      width: lerpDouble(a.width, b.width, t)!,
      height: lerpDouble(a.height, b.height, t)!,
      thumbSize: lerpDouble(a.thumbSize, b.thumbSize, t)!,
      iconSize: lerpDouble(a.iconSize, b.iconSize, t)!,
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
        thumbColor,
        activeContentColor,
        contentColor,
        width,
        height,
        thumbSize,
        iconSize,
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
      other is GooeySwitchStyle && listEquals(_values, other._values);

  @override
  int get hashCode => Object.hashAll(_values);
}
