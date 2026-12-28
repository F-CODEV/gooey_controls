import 'package:flutter/widgets.dart';

import 'gooey_chips_style.dart';

/// Provides a [GooeyChipsStyle] to every `GooeyChips` below it.
///
/// A style passed directly to a group takes precedence.
class GooeyChipsTheme extends InheritedTheme {
  /// Creates a theme for the chips in [child].
  const GooeyChipsTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The style shared with descendants.
  final GooeyChipsStyle data;

  /// The closest style above [context], if any.
  static GooeyChipsStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GooeyChipsTheme>()?.data;

  @override
  bool updateShouldNotify(GooeyChipsTheme oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GooeyChipsTheme(data: data, child: child);
}
