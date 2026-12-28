# gooey_controls

Liquid selection controls for Flutter: a segmented control, a switch and chips.
The selection stretches, drips and merges. No dependencies.

![The segmented control and the switch mid-travel](https://raw.githubusercontent.com/F-CODEV/gooey_controls/main/doc/segmented_switch.png)

![Selected chips merging](https://raw.githubusercontent.com/F-CODEV/gooey_controls/main/doc/chips.png)

## Features

* **Liquid motion**: necks and drops drawn with `CustomPainter`, no shaders.
* **Gestures**: tap, or drag the indicator and the thumb.
* **Accessible**: screen reader semantics, keyboard support, 48 px touch
  targets and reduced motion.
* **Yours**: a style and a theme for each control.
* Right-to-left layouts and text scaling.

## Install

```bash
flutter pub add gooey_controls
```

```dart
import 'package:gooey_controls/gooey_controls.dart';
```

## Usage

The three widgets are controlled: they show the value you give them, and tell
you what the user asked for. Pass `onChanged: null` to disable one.

### Segmented control

```dart
GooeySegmentedControl<Period>(
  segments: const [
    GooeySegment(value: Period.day, label: 'Day', icon: Icons.today),
    GooeySegment(value: Period.week, label: 'Week'),
    GooeySegment(value: Period.month, label: 'Month'),
  ],
  value: period,
  onChanged: (value) => setState(() => period = value),
)
```

Every segment is as wide as the widest one. Use `expand: true` to fill the
width. Keyboard: arrows, Home and End.

### Switch

```dart
GooeySwitch(
  value: wifi,
  onChanged: (value) => setState(() => wifi = value),
  icon: Icons.close,
  activeIcon: Icons.check,
  semanticLabel: 'Wi-Fi',
)
```

Keyboard: Space and Enter. Inside a `ListTile`, wrap the tile with
`MergeSemantics` and leave `semanticLabel` empty, so that screen readers read
the title with the switch.

### Chips

```dart
GooeyChips<String>(
  chips: const [
    GooeyChip(value: 'design', label: 'Design'),
    GooeyChip(value: 'code', label: 'Code'),
    GooeyChip(value: 'motion', label: 'Motion'),
  ],
  selected: interests,
  onChanged: (value) => setState(() => interests = value),
)
```

`onChanged` receives a new set. Use `multiSelect: false` for a single choice
and `allowEmpty: false` to keep at least one chip selected.

## Customize the style

Pass a `style` to one control, or share it with `GooeySegmentedTheme`,
`GooeySwitchTheme` or `GooeyChipsTheme`:

```dart
GooeyChipsTheme(
  data: const GooeyChipsStyle(
    color: Color(0xFF00897B),
    glowColor: Color(0x6600897B),
    gooeyness: 0.7,
  ),
  child: child,
)
```

| Group | Properties |
| --- | --- |
| Color | `color`, `gradient`, `backgroundColor`, `activeContentColor`, `contentColor`, `focusColor`, `glowColor`, `glowRadius`, `disabledOpacity` |
| Liquid | `gooeyness` |
| Motion | `duration`, `curve`, `enableHaptics` |
| Segmented size | `height`, `padding`, `segmentPadding`, `iconSize`, `textStyle` |
| Switch size | `width`, `height`, `thumbSize`, `iconSize`, `thumbColor` |
| Chips size | `height`, `padding`, `spacing`, `runSpacing`, `iconSize`, `textStyle` |

![A preferences screen](https://raw.githubusercontent.com/F-CODEV/gooey_controls/main/doc/preferences.png)

## Things to know

* The default track colors are translucent grey, so they work on light and dark
  surfaces. The labels use the ambient text color.
* The segmented control does not scroll. Use it for a few short options.
* Selected chips only merge with neighbours of the same row.

## Example

The [`example`](https://github.com/F-CODEV/gooey_controls/tree/main/example)
app lets you change the color, the gooeyness and the duration, and shows the
controls in a preferences screen.

## Issues and contributions

Please use the
[issue tracker](https://github.com/F-CODEV/gooey_controls/issues).
