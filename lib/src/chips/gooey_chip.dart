import 'package:flutter/widgets.dart';

/// One option of a `GooeyChips`.
@immutable
class GooeyChip<T> {
  /// Creates a chip.
  const GooeyChip({required this.value, required this.label, this.icon});

  /// What the group reports when this chip is chosen.
  final T value;

  /// Visible text, also read by screen readers.
  final String label;

  /// Shown before [label].
  final IconData? icon;
}
