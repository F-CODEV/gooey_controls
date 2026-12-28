import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'gooey_chip.dart';
import 'gooey_chips_style.dart';
import 'gooey_chips_theme.dart';
import 'gooey_wrap.dart';

/// A group of chips whose selection behaves like liquid.
///
/// The fill grows from where the chip was touched, and selected neighbours of a
/// row merge into one shape.
///
/// ```dart
/// GooeyChips<String>(
///   chips: const [
///     GooeyChip(value: 'new', label: 'New'),
///     GooeyChip(value: 'used', label: 'Used'),
///   ],
///   selected: filters,
///   onChanged: (value) => setState(() => filters = value),
/// )
/// ```
class GooeyChips<T> extends StatefulWidget {
  /// Creates the group. The values of [chips] must be different.
  const GooeyChips({
    super.key,
    required this.chips,
    required this.selected,
    required this.onChanged,
    this.multiSelect = true,
    this.allowEmpty = true,
    this.style,
  });

  /// The options.
  final List<GooeyChip<T>> chips;

  /// The selected values. This widget never changes them by itself.
  final Set<T> selected;

  /// Called with the new selection, a new set. The group is disabled when this
  /// is `null`.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether more than one chip can be selected.
  final bool multiSelect;

  /// Whether the last selected chip can be unselected.
  final bool allowEmpty;

  /// Look and motion. Defaults to the closest [GooeyChipsTheme], then to
  /// `const GooeyChipsStyle()`.
  final GooeyChipsStyle? style;

  @override
  State<GooeyChips<T>> createState() => _GooeyChipsState<T>();
}

class _ChipState {
  _ChipState(this.fill, {required this.selected});

  final AnimationController fill;
  // What the animation is heading to. Kept here because the parent may change
  // and pass again the same set.
  bool selected;
  Offset? origin;
  bool focused = false;
}

class _GooeyChipsState<T> extends State<GooeyChips<T>>
    with TickerProviderStateMixin {
  final Map<T, _ChipState> _chips = <T, _ChipState>{};

  GooeyChipsStyle _style = const GooeyChipsStyle();
  bool _reducedMotion = false;

  static const Duration _fade = Duration(milliseconds: 200);

  bool get _enabled => widget.onChanged != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateStyle();
    _sync();
  }

  @override
  void didUpdateWidget(GooeyChips<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateStyle();
    _sync();
  }

  void _updateStyle() {
    _style = widget.style ??
        GooeyChipsTheme.maybeOf(context) ??
        const GooeyChipsStyle();
    _reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  // Creates and removes the state of the chips and animates the changes.
  void _sync() {
    final values = <T>{
      for (final GooeyChip<T> chip in widget.chips) chip.value,
    };
    assert(values.length == widget.chips.length, 'Chip values must differ.');
    _chips.removeWhere((T value, _ChipState state) {
      if (values.contains(value)) return false;
      state.fill.dispose();
      return true;
    });
    final Duration duration = _reducedMotion ? _fade : _style.duration;
    for (final T value in values) {
      final bool selected = widget.selected.contains(value);
      final _ChipState state = _chips.putIfAbsent(
        value,
        () => _ChipState(
          AnimationController(
            vsync: this,
            value: selected ? 1 : 0,
            // Reduced motion is handled here, with a plain fade.
            animationBehavior: AnimationBehavior.preserve,
          ),
          selected: selected,
        ),
      );
      state.fill.duration = duration;
      if (state.selected == selected) continue;
      state.selected = selected;
      selected ? state.fill.forward() : state.fill.reverse();
    }
  }

  @override
  void dispose() {
    for (final _ChipState state in _chips.values) {
      state.fill.dispose();
    }
    super.dispose();
  }

  void _toggle(T value) {
    if (!_enabled) return;
    final Set<T> next = Set<T>.of(widget.selected);
    if (next.contains(value)) {
      if (!widget.allowEmpty && next.length == 1) return;
      next.remove(value);
    } else {
      if (!widget.multiSelect) next.clear();
      next.add(value);
    }
    if (_style.enableHaptics) HapticFeedback.selectionClick();
    widget.onChanged!(next);
  }

  double _amount(_ChipState state) {
    final double t = state.fill.value;
    return _reducedMotion ? t : _style.curve.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final GooeyChipsStyle style = _style;
    final TextStyle textStyle =
        DefaultTextStyle.of(context).style.merge(style.textStyle);
    final Color contentColor =
        style.contentColor ?? textStyle.color ?? const Color(0xFF808080);
    final double inset = style.height < 48 ? (48 - style.height) / 2 : 0;

    final Widget group = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        for (final _ChipState state in _chips.values) state.fill,
      ]),
      builder: (BuildContext context, _) => GooeyWrap(
        style: style,
        inset: inset,
        reducedMotion: _reducedMotion,
        spacing: style.spacing,
        runSpacing: style.runSpacing,
        fills: <ChipFill>[
          for (final GooeyChip<T> chip in widget.chips)
            ChipFill(
              _amount(_chips[chip.value]!),
              origin: _chips[chip.value]!.origin,
              focused: _chips[chip.value]!.focused,
            ),
        ],
        children: <Widget>[
          for (final GooeyChip<T> chip in widget.chips)
            _buildChip(
              chip,
              textStyle,
              Color.lerp(
                contentColor,
                style.activeContentColor,
                _amount(_chips[chip.value]!).clamp(0.0, 1.0),
              )!,
              inset,
            ),
        ],
      ),
    );

    return _enabled
        ? group
        : Opacity(opacity: style.disabledOpacity, child: group);
  }

  Widget _buildChip(
    GooeyChip<T> chip,
    TextStyle textStyle,
    Color color,
    double inset,
  ) {
    final _ChipState state = _chips[chip.value]!;
    final bool selected = widget.selected.contains(chip.value);
    final IconData? icon = chip.icon;
    return Semantics(
      key: ValueKey<T>(chip.value),
      container: true,
      button: true,
      enabled: _enabled,
      label: chip.label,
      checked: widget.multiSelect ? selected : null,
      selected: widget.multiSelect ? null : selected,
      inMutuallyExclusiveGroup: widget.multiSelect ? null : true,
      onTap: _enabled ? () => _toggle(chip.value) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              state.origin = null;
              _toggle(chip.value);
              return null;
            },
          ),
        },
        onShowFocusHighlight: (bool value) =>
            setState(() => state.focused = value),
        mouseCursor:
            _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled
                ? (TapDownDetails details) =>
                    state.origin = details.localPosition
                : null,
            onTap: _enabled ? () => _toggle(chip.value) : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: inset),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: _style.height),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: _style.padding),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (icon != null) ...<Widget>[
                          Icon(icon, size: _style.iconSize, color: color),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            chip.label,
                            style: textStyle.copyWith(color: color),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
