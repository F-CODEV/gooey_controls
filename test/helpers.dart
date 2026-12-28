import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hosts [child] in a [WidgetsApp], which gives it shortcuts and an overlay.
Widget app(
  Widget child, {
  bool reducedMotion = false,
  TextDirection direction = TextDirection.ltr,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    builder: (context, _) => Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion,
          textScaler: textScaler,
        ),
        child: DefaultTextStyle(
          style: const TextStyle(color: Color(0xFF202020), fontSize: 14),
          child: FocusScope(autofocus: true, child: Center(child: child)),
        ),
      ),
    ),
  );
}

/// Pumps frames and fails on any exception until the animations end.
Future<void> frames(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull);
  }
  expect(tester.hasRunningAnimations, isFalse);
}
