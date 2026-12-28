import 'package:flutter/widgets.dart';

import 'gooey_segmented_style.dart';

/// Provides a [GooeySegmentedStyle] to every `GooeySegmentedControl` below it.
///
/// A style passed directly to a control takes precedence.
class GooeySegmentedTheme extends InheritedTheme {
  /// Creates a theme for the controls in [child].
  const GooeySegmentedTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The style shared with descendants.
  final GooeySegmentedStyle data;

  /// The closest style above [context], if any.
  static GooeySegmentedStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GooeySegmentedTheme>()?.data;

  @override
  bool updateShouldNotify(GooeySegmentedTheme oldWidget) =>
      data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GooeySegmentedTheme(data: data, child: child);
}
