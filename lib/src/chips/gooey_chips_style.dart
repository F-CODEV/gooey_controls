import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The look and motion of a `GooeyChips`.
///
/// Every value has a default, so override only what you need.
@immutable
class GooeyChipsStyle {
  /// Creates a style.
  const GooeyChipsStyle({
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
    this.height = 36,
    this.padding = 14,
    this.spacing = 8,
    this.runSpacing = 0,
    this.disabledOpacity = 0.4,
    this.focusColor,
    this.glowColor = const Color(0x66D6246E),
    this.glowRadius = 6,
    this.gooeyness = 0.5,
    this.duration = const Duration(milliseconds: 400),
    this.curve = Curves.easeOutCubic,
    this.enableHaptics = true,
  });

  /// Fill color of a selected chip. Ignored when [gradient] is set.
  final Color color;

  /// Gradient of the selected chips, spread over all of them.
  final Gradient? gradient;

  /// Fill color of the other chips.
  final Color backgroundColor;

  /// Color of the label and icon of a selected chip.
  final Color activeContentColor;

  /// Color of the other labels. Defaults to the ambient text color.
  final Color? contentColor;

  /// Style of the labels. It is merged over the ambient [DefaultTextStyle].
  final TextStyle textStyle;

  /// Size of the icons.
  final double iconSize;

  /// Minimum visible height of a chip. The touch target is at least 48.
  final double height;

  /// Horizontal space around the content of a chip.
  final double padding;

  /// Space between chips of a row. Selected neighbours are joined across it.
  final double spacing;

  /// Extra space between rows.
  final double runSpacing;

  /// Opacity of a disabled group.
  final double disabledOpacity;

  /// Color of the keyboard focus ring. Defaults to [color].
  final Color? focusColor;

  /// Color of the glow of the selected chips.
  final Color glowColor;

  /// Blur radius of the glow. 0 disables it.
  final double glowRadius;

  /// Thickness of the liquid necks, from 0 (thin) to 1 (thick).
  final double gooeyness;

  /// Duration of the fill of a chip.
  final Duration duration;

  /// Easing of the fill.
  final Curve curve;

  /// Whether changing the selection produces a light haptic.
  final bool enableHaptics;

  /// Returns a copy with the given values replaced.
  GooeyChipsStyle copyWith({
    Color? color,
    Gradient? gradient,
    Color? backgroundColor,
    Color? activeContentColor,
    Color? contentColor,
    TextStyle? textStyle,
    double? iconSize,
    double? height,
    double? padding,
    double? spacing,
    double? runSpacing,
    double? disabledOpacity,
    Color? focusColor,
    Color? glowColor,
    double? glowRadius,
    double? gooeyness,
    Duration? duration,
    Curve? curve,
    bool? enableHaptics,
  }) {
    return GooeyChipsStyle(
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      activeContentColor: activeContentColor ?? this.activeContentColor,
      contentColor: contentColor ?? this.contentColor,
      textStyle: textStyle ?? this.textStyle,
      iconSize: iconSize ?? this.iconSize,
      height: height ?? this.height,
      padding: padding ?? this.padding,
      spacing: spacing ?? this.spacing,
      runSpacing: runSpacing ?? this.runSpacing,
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
  static GooeyChipsStyle lerp(
    GooeyChipsStyle a,
    GooeyChipsStyle b,
    double t,
  ) {
    final GooeyChipsStyle step = t < 0.5 ? a : b;
    return GooeyChipsStyle(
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
      spacing: lerpDouble(a.spacing, b.spacing, t)!,
      runSpacing: lerpDouble(a.runSpacing, b.runSpacing, t)!,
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
        spacing,
        runSpacing,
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
      other is GooeyChipsStyle && listEquals(_values, other._values);

  @override
  int get hashCode => Object.hashAll(_values);
}
