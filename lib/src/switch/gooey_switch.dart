import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../animation/travel_timeline.dart';
import '../painting/liquid_painter.dart';
import 'gooey_switch_style.dart';
import 'gooey_switch_theme.dart';

/// An on/off switch with a liquid thumb.
///
/// ```dart
/// GooeySwitch(
///   value: wifi,
///   onChanged: (value) => setState(() => wifi = value),
///   semanticLabel: 'Wi-Fi',
/// )
/// ```
///
/// Tap it or drag the thumb. Space and Enter toggle it.
class GooeySwitch extends StatefulWidget {
  /// Creates a switch.
  const GooeySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.icon,
    this.activeIcon,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether it is on. This widget never changes it by itself.
  final bool value;

  /// Called with the value the user asked for. The switch is disabled when
  /// this is `null`.
  final ValueChanged<bool>? onChanged;

  /// Icon on the thumb while off.
  final IconData? icon;

  /// Icon on the thumb while on. Defaults to [icon].
  final IconData? activeIcon;

  /// What screen readers call the switch.
  final String? semanticLabel;

  /// Look and motion. Defaults to the closest [GooeySwitchTheme], then to
  /// `const GooeySwitchStyle()`.
  final GooeySwitchStyle? style;

  /// Focus of the switch.
  final FocusNode? focusNode;

  /// Whether to take the focus when first built.
  final bool autofocus;

  @override
  State<GooeySwitch> createState() => _GooeySwitchState();
}

class _GooeySwitchState extends State<GooeySwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _travel = AnimationController(
    vsync: this,
    value: 1,
    // Reduced motion is handled here, with a plain fade.
    animationBehavior: AnimationBehavior.preserve,
  );

  GooeySwitchStyle _style = const GooeySwitchStyle();
  bool _reducedMotion = false;
  late double _from = widget.value ? 1 : 0;
  late bool _to = widget.value;
  // Position of the thumb while it is being dragged.
  double? _drag;
  bool _focused = false;

  static const Duration _fade = Duration(milliseconds: 200);

  bool get _enabled => widget.onChanged != null;

  double get _target => _to ? 1 : 0;

  TravelFrame get _frame {
    final double? drag = _drag;
    if (drag != null) return TravelFrame(position: drag);
    if (_reducedMotion) return TravelFrame(position: _target);
    return travel(_from, _target, _travel.value, curve: _style.curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateStyle();
  }

  @override
  void didUpdateWidget(GooeySwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateStyle();
    if (!_enabled) _drag = null;
    if (widget.value != _to && _drag == null) _moveTo(widget.value);
  }

  void _updateStyle() {
    _style = widget.style ??
        GooeySwitchTheme.maybeOf(context) ??
        const GooeySwitchStyle();
    _reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _travel.duration = _reducedMotion ? _fade : _style.duration;
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  // Starts from wherever the thumb is now.
  void _moveTo(bool value) {
    _from = _frame.position;
    _drag = null;
    _to = value;
    _travel.forward(from: _from == _target ? 1 : 0);
  }

  void _ask(bool value) {
    if (!_enabled || value == widget.value) return;
    if (_style.enableHaptics) HapticFeedback.selectionClick();
    widget.onChanged!(value);
  }

  void _toggle() => _ask(!widget.value);

  // Dragging.

  double get _range => _style.width - _style.height;

  void _onDragStart(DragStartDetails details) {
    setState(() {
      _drag = _frame.position;
      _travel.stop();
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final double? drag = _drag;
    if (drag == null || _range <= 0) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double delta = details.delta.dx / _range;
    setState(() {
      _drag = (drag + (rtl ? -delta : delta)).clamp(0, 1).toDouble();
    });
  }

  void _onDragEnd() {
    final double? drag = _drag;
    if (drag == null) return;
    // Back to the current value; if the parent accepts the new one, the thumb
    // changes course on the way.
    setState(() => _moveTo(widget.value));
    _ask(drag > 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final GooeySwitchStyle style = _style;

    Widget control = SizedBox(
      width: style.width < 48 ? 48 : style.width,
      height: style.height < 48 ? 48 : style.height,
      child: AnimatedBuilder(
        animation: _travel,
        builder: (BuildContext context, _) {
          final bool fading = _reducedMotion && _drag == null;
          return CustomPaint(
            painter: _SwitchPainter(
              frame: _frame,
              // How far toward "on" the colors are.
              amount: fading
                  ? _from + (_target - _from) * _travel.value
                  : _frame.position.clamp(0.0, 1.0),
              style: style,
              direction: Directionality.of(context),
              focused: _focused,
              icon: widget.icon,
              activeIcon: widget.activeIcon ?? widget.icon,
              fadeFrom: fading ? _from : null,
              fade: _travel.value,
            ),
          );
        },
      ),
    );

    control = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _enabled ? _toggle : null,
      onHorizontalDragStart: _enabled ? _onDragStart : null,
      onHorizontalDragUpdate: _enabled ? _onDragUpdate : null,
      onHorizontalDragEnd: _enabled ? (_) => _onDragEnd() : null,
      onHorizontalDragCancel: _enabled ? _onDragEnd : null,
      child: control,
    );

    control = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _toggle(),
        ),
      },
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      mouseCursor:
          _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: control,
    );

    control = Semantics(
      container: true,
      toggled: widget.value,
      enabled: _enabled,
      label: widget.semanticLabel,
      onTap: _enabled ? _toggle : null,
      child: control,
    );

    return _enabled
        ? control
        : Opacity(opacity: style.disabledOpacity, child: control);
  }
}

class _SwitchPainter extends CustomPainter {
  const _SwitchPainter({
    required this.frame,
    required this.amount,
    required this.style,
    required this.direction,
    required this.focused,
    required this.icon,
    required this.activeIcon,
    required this.fadeFrom,
    required this.fade,
  });

  final TravelFrame frame;
  final double amount;
  final GooeySwitchStyle style;
  final TextDirection direction;
  final bool focused;
  final IconData? icon;
  final IconData? activeIcon;

  // With reduced motion, the thumb at [fadeFrom] fades out while the one at
  // the destination fades in.
  final double? fadeFrom;
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect track = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: style.width,
      height: style.height,
    );
    _paintTrack(canvas, track);
    if (focused) {
      paintFocusRing(canvas, track, style.focusColor ?? style.color);
    }

    Offset center(double position) {
      final double x = track.left +
          track.height / 2 +
          (track.width - track.height) * position;
      return Offset(
        direction == TextDirection.rtl ? size.width - x : x,
        track.center.dy,
      );
    }

    void thumb(double position, {double opacity = 1, TravelFrame? shape}) {
      final Rect head = Rect.fromCenter(
        center: center(position),
        width: style.thumbSize * (shape?.stretch ?? 1),
        height: style.thumbSize * (shape?.squash ?? 1),
      );
      paintLiquid(
        canvas,
        liquidPath(
          head,
          drop: center(shape?.dropPosition ?? 0),
          dropRadius: style.thumbSize / 2 * (shape?.dropScale ?? 0),
          gooeyness: style.gooeyness,
        ),
        color: style.thumbColor,
        glowColor: style.glowColor,
        glowRadius: 0,
        opacity: opacity,
      );
      _paintIcon(canvas, head.center, position > 0.5, opacity);
    }

    final double? from = fadeFrom;
    if (from == null || from == frame.position) {
      thumb(frame.position, shape: frame);
    } else {
      thumb(from, opacity: 1 - fade);
      thumb(frame.position, opacity: fade);
    }
  }

  void _paintTrack(Canvas canvas, Rect track) {
    final Path path = pillPath(track);
    canvas.drawPath(path, Paint()..color = style.backgroundColor);
    paintLiquid(
      canvas,
      path,
      color: style.color,
      gradient: style.gradient,
      glowColor: style.glowColor,
      glowRadius: style.glowRadius,
      opacity: amount.clamp(0.0, 1.0),
    );
  }

  void _paintIcon(Canvas canvas, Offset center, bool on, double opacity) {
    final IconData? data = on ? activeIcon : icon;
    if (data == null || opacity <= 0) return;
    final Color color = on ? style.activeContentColor : style.contentColor;
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(data.codePoint),
        style: TextStyle(
          fontFamily: data.fontFamily,
          package: data.fontPackage,
          fontSize: style.iconSize,
          color: color.withAlpha((color.a * opacity * 255).round()),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_SwitchPainter oldDelegate) => true;
}
