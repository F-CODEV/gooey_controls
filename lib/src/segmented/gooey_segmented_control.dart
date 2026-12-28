import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../animation/travel_timeline.dart';
import '../painting/liquid_painter.dart';
import 'gooey_segment.dart';
import 'gooey_segmented_style.dart';
import 'gooey_segmented_theme.dart';

/// A row of options whose indicator travels like a drop of liquid.
///
/// ```dart
/// GooeySegmentedControl<Period>(
///   segments: const [
///     GooeySegment(value: Period.day, label: 'Day'),
///     GooeySegment(value: Period.week, label: 'Week'),
///   ],
///   value: period,
///   onChanged: (value) => setState(() => period = value),
/// )
/// ```
///
/// Tap a segment, or drag the indicator and let go. The keyboard moves it with
/// the arrows, Home and End.
class GooeySegmentedControl<T> extends StatefulWidget {
  /// Creates the control. [value] must be the value of one of the [segments].
  const GooeySegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : assert(segments.length >= 2, 'At least two segments are needed.');

  /// The options, two or more, with different values.
  final List<GooeySegment<T>> segments;

  /// The selected value. This widget never changes it by itself.
  final T value;

  /// Called with the option the user chose. The control is disabled when this
  /// is `null`.
  final ValueChanged<T>? onChanged;

  /// Whether to fill the available width. Otherwise every segment is as wide
  /// as the widest one needs. Needs a bounded width.
  final bool expand;

  /// Look and motion. Defaults to the closest [GooeySegmentedTheme], then to
  /// `const GooeySegmentedStyle()`.
  final GooeySegmentedStyle? style;

  /// Focus of the control.
  final FocusNode? focusNode;

  /// Whether to take the focus when first built.
  final bool autofocus;

  @override
  State<GooeySegmentedControl<T>> createState() =>
      _GooeySegmentedControlState<T>();
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.step, {this.toEnd = false});

  /// -1 or 1, toward the start or the end.
  final int step;
  final bool toEnd;
}

/// A horizontal drag that only competes when it starts on the indicator, so
/// that the rest of the control leaves the gesture to its ancestors.
class _IndicatorDragRecognizer extends HorizontalDragGestureRecognizer {
  _IndicatorDragRecognizer({super.debugOwner});

  bool Function(Offset position)? startsOnIndicator;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      (startsOnIndicator?.call(event.localPosition) ?? false) &&
      super.isPointerAllowed(event);
}

class _GooeySegmentedControlState<T> extends State<GooeySegmentedControl<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _travel = AnimationController(
    vsync: this,
    value: 1,
    // Reduced motion is handled here, with a plain fade.
    animationBehavior: AnimationBehavior.preserve,
  );

  GooeySegmentedStyle _style = const GooeySegmentedStyle();
  bool _reducedMotion = false;
  late double _from = _selected.toDouble();
  late int _to = _selected;
  // Position of the indicator while it is being dragged.
  double? _drag;
  bool _focused = false;

  static const Duration _fade = Duration(milliseconds: 200);

  int get _count => widget.segments.length;

  int get _selected {
    final int index = widget.segments.indexWhere(
      (GooeySegment<T> segment) => segment.value == widget.value,
    );
    assert(index >= 0, 'value is not the value of any segment.');
    return index < 0 ? 0 : index;
  }

  bool get _enabled => widget.onChanged != null;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  TravelFrame get _frame {
    final double? drag = _drag;
    if (drag != null) return TravelFrame(position: drag);
    if (_reducedMotion) return TravelFrame(position: _to.toDouble());
    return travel(_from, _to.toDouble(), _travel.value, curve: _style.curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateStyle();
  }

  @override
  void didUpdateWidget(GooeySegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateStyle();
    if (!_enabled) _drag = null;
    if (oldWidget.segments.length != _count) {
      _to = _selected;
      _from = _to.toDouble();
      _drag = null;
      _travel.value = 1;
    } else if (_selected != _to && _drag == null) {
      _moveTo(_selected);
    }
  }

  void _updateStyle() {
    _style = widget.style ??
        GooeySegmentedTheme.maybeOf(context) ??
        const GooeySegmentedStyle();
    _reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _travel.duration = _reducedMotion ? _fade : _style.duration;
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  // Starts from wherever the indicator is now.
  void _moveTo(int index) {
    _from = _frame.position;
    _drag = null;
    _to = index;
    _travel.forward(from: _from == index ? 1 : 0);
  }

  void _choose(int index) {
    if (!_enabled || index == _selected) return;
    if (_style.enableHaptics) HapticFeedback.selectionClick();
    widget.onChanged!(widget.segments[index].value);
  }

  // Dragging.

  double _width = 0;

  double get _segmentWidth => (_width - _style.padding * 2) / _count;

  // Position in segment units of a point of the control.
  double _positionAt(double x) {
    final double fromStart = _rtl ? _width - x : x;
    return (fromStart - _style.padding) / _segmentWidth - 0.5;
  }

  bool _startsOnIndicator(Offset local) {
    if (!_enabled) return false;
    _width = context.size?.width ?? 0;
    return (_positionAt(local.dx) - _frame.position).abs() <= 0.5;
  }

  void _onDragStart(DragStartDetails details) {
    setState(() {
      _drag = _frame.position;
      _travel.stop();
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final double? drag = _drag;
    if (drag == null) return;
    final double delta = details.delta.dx / _segmentWidth;
    setState(() {
      _drag = (drag + (_rtl ? -delta : delta)).clamp(0, _count - 1).toDouble();
    });
  }

  void _onDragEnd() {
    final double? drag = _drag;
    if (drag == null) return;
    // Back to the current value; if the parent accepts the new one, the
    // indicator changes course on the way.
    setState(() => _moveTo(_selected));
    _choose(drag.round());
  }

  // Keyboard.

  void _onMove(_MoveIntent intent) {
    final int step = _rtl && !intent.toEnd ? -intent.step : intent.step;
    final int index = intent.toEnd
        ? (intent.step < 0 ? 0 : _count - 1)
        : (_selected + step).clamp(0, _count - 1);
    _choose(index);
  }

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(-1),
    SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(1),
    SingleActivator(LogicalKeyboardKey.home): _MoveIntent(-1, toEnd: true),
    SingleActivator(LogicalKeyboardKey.end): _MoveIntent(1, toEnd: true),
  };

  // Building.

  // How much of the indicator covers the segment [index].
  double _cover(int index, TravelFrame frame) {
    if (_reducedMotion && _drag == null) {
      final double t = _travel.value;
      if (index == _to) return _from == _to ? 1 : t;
      return index == _from.round() ? 1 - t : 0;
    }
    return (1 - (index - frame.position).abs()).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final GooeySegmentedStyle style = _style;
    final TextDirection direction = Directionality.of(context);
    final TextStyle textStyle =
        DefaultTextStyle.of(context).style.merge(style.textStyle);
    final Color contentColor =
        style.contentColor ?? textStyle.color ?? const Color(0xFF808080);

    Widget control = AnimatedBuilder(
      animation: _travel,
      builder: (BuildContext context, _) {
        final TravelFrame frame = _frame;
        final Widget row = Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < _count; i++)
              Expanded(
                child: _buildSegment(
                  i,
                  textStyle,
                  Color.lerp(
                    contentColor,
                    style.activeContentColor,
                    _cover(i, frame),
                  )!,
                ),
              ),
          ],
        );
        return CustomPaint(
          painter: _SegmentedPainter(
            frame: frame,
            style: style,
            count: _count,
            direction: direction,
            focused: _focused,
            fadeFrom: _reducedMotion && _drag == null ? _from : null,
            fade: _travel.value,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: style.padding),
            // Makes every segment as wide as the widest one.
            child: widget.expand ? row : IntrinsicWidth(child: row),
          ),
        );
      },
    );

    control = RawGestureDetector(
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory>{
        _IndicatorDragRecognizer:
            GestureRecognizerFactoryWithHandlers<_IndicatorDragRecognizer>(
          () => _IndicatorDragRecognizer(debugOwner: this),
          (_IndicatorDragRecognizer recognizer) => recognizer
            ..startsOnIndicator = _startsOnIndicator
            ..onStart = _onDragStart
            ..onUpdate = _onDragUpdate
            ..onEnd = ((_) => _onDragEnd())
            ..onCancel = _onDragEnd
            ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context),
        ),
      },
      child: control,
    );

    control = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      shortcuts: _shortcuts,
      actions: <Type, Action<Intent>>{
        _MoveIntent: CallbackAction<_MoveIntent>(onInvoke: _onMove),
      },
      onShowFocusHighlight: (bool value) => setState(() => _focused = value),
      mouseCursor:
          _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: control,
    );

    return _enabled
        ? control
        : Opacity(opacity: style.disabledOpacity, child: control);
  }

  Widget _buildSegment(int index, TextStyle textStyle, Color color) {
    final GooeySegment<T> segment = widget.segments[index];
    final IconData? icon = segment.icon;
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: index == _selected,
      enabled: _enabled,
      label: segment.label,
      onTap: _enabled ? () => _choose(index) : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _enabled ? () => _choose(index) : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: _style.height,
              minWidth: 48,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: _style.segmentPadding,
                vertical: _style.padding,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: _style.iconSize, color: color),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      segment.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedPainter extends CustomPainter {
  const _SegmentedPainter({
    required this.frame,
    required this.style,
    required this.count,
    required this.direction,
    required this.focused,
    required this.fadeFrom,
    required this.fade,
  });

  final TravelFrame frame;
  final GooeySegmentedStyle style;
  final int count;
  final TextDirection direction;
  final bool focused;

  // With reduced motion, the indicator at [fadeFrom] fades out while the one
  // at the destination fades in.
  final double? fadeFrom;
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect track = Offset.zero & size;
    canvas.drawPath(pillPath(track), Paint()..color = style.backgroundColor);
    if (focused) {
      paintFocusRing(canvas, track, style.focusColor ?? style.color);
    }

    final double width = (size.width - style.padding * 2) / count;
    final double height = size.height - style.padding * 2;
    Offset center(double position) {
      final double x = style.padding + width * (position + 0.5);
      return Offset(
        direction == TextDirection.rtl ? size.width - x : x,
        size.height / 2,
      );
    }

    void pill(double position, {double opacity = 1, TravelFrame? shape}) {
      final Rect head = Rect.fromCenter(
        center: center(position),
        width: width * (shape?.stretch ?? 1),
        height: height * (shape?.squash ?? 1),
      );
      paintLiquid(
        canvas,
        liquidPath(
          head,
          drop: center(shape?.dropPosition ?? 0),
          dropRadius: height / 2 * (shape?.dropScale ?? 0),
          gooeyness: style.gooeyness,
        ),
        color: style.color,
        gradient: style.gradient,
        glowColor: style.glowColor,
        glowRadius: style.glowRadius,
        opacity: opacity,
      );
    }

    final double? from = fadeFrom;
    if (from == null || from == frame.position) {
      pill(frame.position, shape: frame);
    } else {
      pill(from, opacity: 1 - fade);
      pill(frame.position, opacity: fade);
    }
  }

  @override
  bool shouldRepaint(_SegmentedPainter oldDelegate) => true;
}
