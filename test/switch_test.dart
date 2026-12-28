import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_controls/gooey_controls.dart';

import 'helpers.dart';

Widget _switch(
  ValueNotifier<bool> value, {
  bool accept = true,
  bool enabled = true,
  FocusNode? focusNode,
}) {
  return ValueListenableBuilder<bool>(
    valueListenable: value,
    builder: (_, bool on, __) => GooeySwitch(
      focusNode: focusNode,
      value: on,
      semanticLabel: 'Wi-Fi',
      icon: const IconData(0x2715),
      activeIcon: const IconData(0x2713),
      onChanged: enabled
          ? (bool next) {
              if (accept) value.value = next;
            }
          : null,
    ),
  );
}

void main() {
  testWidgets('a tap toggles it', (tester) async {
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(app(_switch(value)));
    expect(tester.getSize(find.byType(GooeySwitch)), const Size(60, 48));
    await tester.tap(find.byType(GooeySwitch));
    expect(value.value, isTrue);
    await frames(tester);
    await tester.tap(find.byType(GooeySwitch));
    expect(value.value, isFalse);
    await frames(tester);
  });

  testWidgets('dragging past the middle turns it on', (tester) async {
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(app(_switch(value)));
    await tester.drag(find.byType(GooeySwitch), const Offset(40, 0));
    expect(value.value, isTrue);
    await frames(tester);
    await tester.drag(find.byType(GooeySwitch), const Offset(-40, 0));
    expect(value.value, isFalse);
    await frames(tester);
  });

  testWidgets('dragging is mirrored in right-to-left layouts', (tester) async {
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(
      app(_switch(value), direction: TextDirection.rtl),
    );
    await tester.drag(find.byType(GooeySwitch), const Offset(-40, 0));
    expect(value.value, isTrue);
    await frames(tester);
  });

  testWidgets('returns when the parent keeps the value', (tester) async {
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(app(_switch(value, accept: false)));
    await tester.drag(find.byType(GooeySwitch), const Offset(40, 0));
    await frames(tester);
    expect(value.value, isFalse);
  });

  testWidgets('Space and Enter toggle it', (tester) async {
    final value = ValueNotifier<bool>(false);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(app(_switch(value, focusNode: focus)));
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(value.value, isTrue);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(value.value, isFalse);
    await frames(tester);
  });

  testWidgets('disabled ignores input', (tester) async {
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(app(_switch(value, enabled: false)));
    await tester.tap(find.byType(GooeySwitch));
    await tester.drag(find.byType(GooeySwitch), const Offset(40, 0));
    await frames(tester);
    expect(value.value, isFalse);
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
  });

  testWidgets('tells screen readers its state', (tester) async {
    final handle = tester.ensureSemantics();
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(app(_switch(value)));
    final SemanticsNode node = tester.getSemantics(find.byType(GooeySwitch));
    expect(
      node,
      // isSemantics does not exist in the oldest supported Flutter.
      // ignore: deprecated_member_use
      containsSemantics(
        label: 'Wi-Fi',
        hasToggledState: true,
        isToggled: false,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Wi-Fi'),
      SemanticsAction.tap,
    );
    expect(value.value, isTrue);
    await frames(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('fades with reduced motion', (tester) async {
    final value = ValueNotifier<bool>(false);
    await tester.pumpWidget(app(_switch(value), reducedMotion: true));
    await tester.tap(find.byType(GooeySwitch));
    await frames(tester);
    expect(value.value, isTrue);
  });

  test('style lerps and compares', () {
    const a = GooeySwitchStyle();
    final b = a.copyWith(width: 80, color: const Color(0xFF000000));
    expect(a.copyWith(), a);
    expect(a, isNot(b));
    expect(GooeySwitchStyle.lerp(a, b, 1), b);
    expect(GooeySwitchStyle.lerp(a, b, 0.5).width, 70);
  });
}
