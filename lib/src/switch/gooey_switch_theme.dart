import 'package:flutter/widgets.dart';

import 'gooey_switch_style.dart';

/// Provides a [GooeySwitchStyle] to every `GooeySwitch` below it.
///
/// A style passed directly to a switch takes precedence.
class GooeySwitchTheme extends InheritedTheme {
  /// Creates a theme for the switches in [child].
  const GooeySwitchTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The style shared with descendants.
  final GooeySwitchStyle data;

  /// The closest style above [context], if any.
  static GooeySwitchStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GooeySwitchTheme>()?.data;

  @override
  bool updateShouldNotify(GooeySwitchTheme oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GooeySwitchTheme(data: data, child: child);
}
