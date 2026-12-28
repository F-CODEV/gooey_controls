import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_controls/gooey_controls.dart';

import 'helpers.dart';

const List<String> _labels = <String>['Day', 'Week', 'Month'];

class _Host extends StatelessWidget {
  const _Host(
    this.value, {
    this.accept = true,
    this.enabled = true,
    this.expand = false,
    this.focusNode,
  });

  final ValueNotifier<String> value;
  final bool accept;
  final bool enabled;
  final bool expand;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: value,
      builder: (_, String selected, __) => GooeySegmentedControl<String>(
        focusNode: focusNode,
        expand: expand,
        segments: <GooeySegment<String>>[
          for (final String label in _labels)
            GooeySegment<String>(value: label, label: label),
        ],
        value: selected,
        onChanged: enabled
            ? (String next) {
                if (accept) value.value = next;
              }
            : null,
      ),
    );
  }
}

Color _color(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.color!;

const Color _active = Color(0xFFFFFFFF);

void main() {
  testWidgets('a tap chooses and the indicator travels', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    expect(_color(tester, 'Day'), _active);

    await tester.tap(find.text('Month'));
    expect(value.value, 'Month');
    await frames(tester);
    expect(_color(tester, 'Month'), _active);
    expect(_color(tester, 'Day'), isNot(_active));
  });

  testWidgets('segments are as wide as the widest, or expand', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    final double narrow =
        tester.getSize(find.byType(GooeySegmentedControl<String>)).width;
    expect(narrow, lessThan(400));

    await tester.pumpWidget(app(_Host(value, expand: true)));
    expect(
      tester.getSize(find.byType(GooeySegmentedControl<String>)).width,
      800,
    );
  });

  testWidgets('dragging the indicator chooses where it is left',
      (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    final Offset from = tester.getCenter(find.text('Day'));
    final Offset to = tester.getCenter(find.text('Month'));

    await tester.dragFrom(from, to - from);
    expect(value.value, 'Month');
    await frames(tester);
    expect(_color(tester, 'Month'), _active);
  });

  testWidgets('a drag from another segment does nothing', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    final Offset from = tester.getCenter(find.text('Month'));
    await tester.dragFrom(from, const Offset(-200, 0));
    await frames(tester);
    expect(value.value, 'Day');
  });

  testWidgets('returns when the parent keeps the value', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value, accept: false)));
    final Offset from = tester.getCenter(find.text('Day'));
    await tester.dragFrom(from, const Offset(200, 0));
    await frames(tester);
    expect(_color(tester, 'Day'), _active);
  });

  testWidgets('changes course in the middle of the way', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    value.value = 'Month';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    value.value = 'Week';
    await frames(tester);
    expect(_color(tester, 'Week'), _active);
  });

  testWidgets('disabled ignores input and looks faded', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value, enabled: false)));
    await tester.tap(find.text('Week'));
    final Offset from = tester.getCenter(find.text('Day'));
    await tester.dragFrom(from, const Offset(200, 0));
    await frames(tester);
    expect(value.value, 'Day');
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
  });

  for (final TextDirection direction in TextDirection.values) {
    testWidgets('arrows, Home and End move it ($direction)', (tester) async {
      final value = ValueNotifier<String>('Day');
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        app(_Host(value, focusNode: focus), direction: direction),
      );
      focus.requestFocus();
      await tester.pump();

      final bool ltr = direction == TextDirection.ltr;
      await tester.sendKeyEvent(
        ltr ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
      );
      expect(value.value, 'Week');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(value.value, 'Month');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(value.value, 'Day');
      await frames(tester);
    });
  }

  testWidgets('mirrors in right-to-left layouts', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value), direction: TextDirection.rtl));
    final Offset from = tester.getCenter(find.text('Day'));
    final Offset to = tester.getCenter(find.text('Month'));
    expect(to.dx, lessThan(from.dx));
    await tester.dragFrom(from, to - from);
    expect(value.value, 'Month');
    await frames(tester);
  });

  testWidgets('tells screen readers what is selected', (tester) async {
    final handle = tester.ensureSemantics();
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    expect(
      tester.getSemantics(find.text('Day')),
      // isSemantics does not exist in the oldest supported Flutter.
      // ignore: deprecated_member_use
      containsSemantics(
        label: 'Day',
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Week'),
      SemanticsAction.tap,
    );
    expect(value.value, 'Week');
    await frames(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('grows with the text scale', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value)));
    final Finder control = find.byType(GooeySegmentedControl<String>);
    expect(tester.getSize(control).height, 48);
    await tester.pumpWidget(
      app(_Host(value), textScaler: const TextScaler.linear(3)),
    );
    expect(tester.getSize(control).height, greaterThan(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fades with reduced motion', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(app(_Host(value), reducedMotion: true));
    await tester.tap(find.text('Month'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_color(tester, 'Day'), isNot(_active));
    expect(_color(tester, 'Week'), const Color(0xFF202020));
    await frames(tester);
    expect(_color(tester, 'Month'), _active);
  });

  test('style lerps and compares', () {
    const a = GooeySegmentedStyle();
    final b = a.copyWith(height: 60, color: const Color(0xFF000000));
    expect(a.copyWith(), a);
    expect(a, isNot(b));
    expect(GooeySegmentedStyle.lerp(a, b, 1), b);
    expect(GooeySegmentedStyle.lerp(a, b, 0.5).height, 54);
  });

  testWidgets('takes its style from the theme', (tester) async {
    final value = ValueNotifier<String>('Day');
    await tester.pumpWidget(
      app(
        GooeySegmentedTheme(
          data: const GooeySegmentedStyle(height: 64),
          child: _Host(value),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(GooeySegmentedControl<String>)).height,
      64,
    );
  });
}
