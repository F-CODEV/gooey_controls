import 'package:flutter/widgets.dart';

/// One option of a `GooeySegmentedControl`.
@immutable
class GooeySegment<T> {
  /// Creates a segment.
  const GooeySegment({required this.value, required this.label, this.icon});

  /// What the control reports when this segment is chosen.
  final T value;

  /// Visible text, also read by screen readers.
  final String label;

  /// Shown before [label].
  final IconData? icon;
}
