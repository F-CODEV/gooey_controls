import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_controls/gooey_controls.dart';
import 'package:gooey_controls/src/chips/gooey_wrap.dart';

import 'helpers.dart';

const List<String> _labels = <String>['New', 'Used', 'Sale'];

class _Host {
  _Host([Set<String>? initial])
      : selected = ValueNotifier<Set<String>>(initial ?? <String>{});

  final ValueNotifier<Set<String>> selected;

  Widget build({
    bool multiSelect = true,
    bool allowEmpty = true,
    bool enabled = true,
  }) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: selected,
      builder: (_, Set<String> value, __) => GooeyChips<String>(
        chips: <GooeyChip<String>>[
          for (final String label in _labels)
            GooeyChip<String>(value: label, label: label),
        ],
        selected: value,
        multiSelect: multiSelect,
        allowEmpty: allowEmpty,
        onChanged: enabled ? (Set<String> next) => selected.value = next : null,
      ),
    );
  }
}

Color _color(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.color!;

const Color _active = Color(0xFFFFFFFF);

/// The liquid shapes, one for each separate blob.
int _blobs(WidgetTester tester) {
  final RenderGooeyWrap wrap =
      tester.renderObject<RenderGooeyWrap>(find.byType(GooeyWrap));
  return wrap.liquidOutline()?.computeMetrics().length ?? 0;
}

void main() {
  testWidgets('taps select several chips', (tester) async {
    final host = _Host();
    await tester.pumpWidget(app(host.build()));
    await tester.tap(find.text('New'));
    await frames(tester);
    await tester.tap(find.text('Sale'));
    await frames(tester);
    expect(host.selected.value, <String>{'New', 'Sale'});
    expect(_color(tester, 'New'), _active);
    expect(_color(tester, 'Used'), isNot(_active));

    await tester.tap(find.text('New'));
    await frames(tester);
    expect(host.selected.value, <String>{'Sale'});
    expect(_color(tester, 'New'), isNot(_active));
  });

  testWidgets('selected neighbours merge', (tester) async {
    final host = _Host(<String>{'New', 'Sale'});
    await tester.pumpWidget(app(host.build()));
    expect(_blobs(tester), 2);

    host.selected.value = <String>{'New', 'Used', 'Sale'};
    await frames(tester);
    expect(_blobs(tester), 1);
  });

  testWidgets('no neck until the fill reaches the neighbour', (tester) async {
    final host = _Host(<String>{'New'});
    await tester.pumpWidget(app(host.build()));
    final RenderGooeyWrap wrap =
        tester.renderObject<RenderGooeyWrap>(find.byType(GooeyWrap));
    final Rect first = wrap.chipRects.first;
    final Offset gap = Offset(first.right + wrap.spacing / 2, first.center.dy);

    await tester.tap(find.text('Used'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(wrap.liquidOutline()!.contains(gap), isFalse);
    await frames(tester);
    expect(wrap.liquidOutline()!.contains(gap), isTrue);
  });

  testWidgets('the fill grows while animating', (tester) async {
    final host = _Host();
    await tester.pumpWidget(app(host.build()));
    await tester.tap(find.text('New'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final RenderGooeyWrap wrap =
        tester.renderObject<RenderGooeyWrap>(find.byType(GooeyWrap));
    expect(
      wrap.liquidOutline()!.getBounds().width,
      lessThan(wrap.chipRects.first.width),
    );
    await frames(tester);
  });

  testWidgets('a single selection replaces the previous one', (tester) async {
    final host = _Host(<String>{'New'});
    await tester.pumpWidget(app(host.build(multiSelect: false)));
    await tester.tap(find.text('Used'));
    await frames(tester);
    expect(host.selected.value, <String>{'Used'});
  });

  testWidgets('the last one stays without allowEmpty', (tester) async {
    final host = _Host(<String>{'New'});
    await tester.pumpWidget(app(host.build(allowEmpty: false)));
    await tester.tap(find.text('New'));
    await frames(tester);
    expect(host.selected.value, <String>{'New'});
  });

  testWidgets('follows a set that the parent changes in place', (tester) async {
    final selected = <String>{};
    late StateSetter update;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (_, StateSetter setState) {
            update = setState;
            return GooeyChips<String>(
              chips: const <GooeyChip<String>>[
                GooeyChip<String>(value: 'New', label: 'New'),
              ],
              selected: selected,
              onChanged: (_) {},
            );
          },
        ),
      ),
    );
    update(() => selected.add('New'));
    await frames(tester);
    expect(_color(tester, 'New'), _active);
  });

  testWidgets('disabled ignores input', (tester) async {
    final host = _Host();
    await tester.pumpWidget(app(host.build(enabled: false)));
    await tester.tap(find.text('New'));
    await frames(tester);
    expect(host.selected.value, isEmpty);
  });

  testWidgets('Tab moves between chips and Space selects', (tester) async {
    final host = _Host();
    await tester.pumpWidget(app(host.build()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(host.selected.value, <String>{'Used'});
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(host.selected.value, isEmpty);
    await frames(tester);
  });

  testWidgets('tells screen readers what is selected', (tester) async {
    final handle = tester.ensureSemantics();
    final host = _Host(<String>{'New'});
    await tester.pumpWidget(app(host.build()));
    expect(
      tester.getSemantics(find.text('New')),
      // isSemantics does not exist in the oldest supported Flutter.
      // ignore: deprecated_member_use
      containsSemantics(
        label: 'New',
        isButton: true,
        hasCheckedState: true,
        isChecked: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Used'),
      SemanticsAction.tap,
    );
    expect(host.selected.value, <String>{'New', 'Used'});
    await frames(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    await tester.pumpWidget(app(host.build(multiSelect: false)));
    expect(
      tester.getSemantics(find.text('Sale')),
      // isSemantics does not exist in the oldest supported Flutter.
      // ignore: deprecated_member_use
      containsSemantics(isInMutuallyExclusiveGroup: true, isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('wraps and grows with the text scale', (tester) async {
    final host = _Host(<String>{'New', 'Used', 'Sale'});
    await tester.pumpWidget(
      app(
        SizedBox(width: 170, child: host.build()),
        textScaler: const TextScaler.linear(2.5),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Sale')).dy,
      greaterThan(tester.getTopLeft(find.text('New')).dy),
    );
  });

  testWidgets('fades with reduced motion', (tester) async {
    final host = _Host();
    await tester.pumpWidget(app(host.build(), reducedMotion: true));
    await tester.tap(find.text('New'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_blobs(tester), 0);
    await frames(tester);
    expect(_blobs(tester), 1);
  });

  test('style lerps and compares', () {
    const a = GooeyChipsStyle();
    final b = a.copyWith(height: 40, color: const Color(0xFF000000));
    expect(a.copyWith(), a);
    expect(a, isNot(b));
    expect(GooeyChipsStyle.lerp(a, b, 1), b);
    expect(GooeyChipsStyle.lerp(a, b, 0.5).height, 38);
  });
}
