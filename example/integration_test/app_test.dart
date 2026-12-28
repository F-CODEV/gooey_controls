import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_controls/gooey_controls.dart';
import 'package:gooey_controls_example/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Finder byKey(String key) => find.byKey(ValueKey<String>(key));

  // Waits for the animation and leaves it on screen for a moment.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  // Drags from [from] in small steps, as a finger does.
  Future<void> drag(WidgetTester tester, Offset from, Offset by) async {
    final TestGesture gesture = await tester.startGesture(from);
    for (var i = 0; i < 30; i++) {
      await gesture.moveBy(by / 30);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester);
  }

  testWidgets('the demo works end to end', (WidgetTester tester) async {
    await tester.pumpWidget(const ExampleApp());
    await settle(tester);

    Period period() =>
        tester.widget<GooeySegmentedControl<Period>>(byKey('period')).value;
    bool on(String key) => tester.widget<GooeySwitch>(byKey(key)).value;
    Set<String> selected(String key) =>
        tester.widget<GooeyChips<String>>(byKey(key)).selected;
    Finder inside(String key, String text) =>
        find.descendant(of: byKey(key), matching: find.text(text));

    // The indicator follows taps and drags.
    await tap(tester, inside('period', 'Month'));
    expect(period(), Period.month);
    final Offset month = tester.getCenter(inside('period', 'Month'));
    final Offset day = tester.getCenter(inside('period', 'Day'));
    await drag(tester, month, day - month);
    expect(period(), Period.day);

    // The switch, by tap and drag.
    await tap(tester, byKey('switch'));
    expect(on('switch'), isTrue);
    await drag(tester, tester.getCenter(byKey('switch')), const Offset(-60, 0));
    expect(on('switch'), isFalse);

    // Chips merge and split.
    await tap(tester, inside('topics', 'Motion'));
    expect(selected('topics'), <String>{'design', 'code', 'motion'});
    await tap(tester, inside('topics', 'Code'));
    expect(selected('topics'), <String>{'design', 'motion'});

    // Disabled controls stay put.
    await tester.scrollUntilVisible(
      byKey('enabled'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    await tap(tester, byKey('enabled'));
    await tester.scrollUntilVisible(
      byKey('switch'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    await tap(tester, byKey('switch'));
    expect(on('switch'), isFalse);

    // Preferences.
    await tap(tester, inside('section', 'Preferences'));
    await tap(tester, byKey('Sounds'));
    expect(on('Sounds'), isTrue);
    await tap(tester, inside('digest', 'Weekly'));
    await tap(tester, inside('interests', 'Games'));
    expect(selected('interests'), <String>{'motion', 'games'});
    expect(tester.takeException(), isNull);
  });
}
