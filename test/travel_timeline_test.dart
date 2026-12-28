import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_controls/src/animation/travel_timeline.dart';

void main() {
  test('starts and ends at rest', () {
    final TravelFrame start = travel(0, 2, 0);
    expect(start.position, 0);
    expect(start.stretch, closeTo(1, 1e-9));
    final TravelFrame end = travel(0, 2, 1);
    expect(end.position, 2);
    expect(end.stretch, 1);
    expect(end.squash, 1);
    expect(end.dropScale, 0);
  });

  test('stretches and leaves a drop on the way', () {
    final TravelFrame middle = travel(0, 1, travelArrival / 2);
    expect(middle.position, closeTo(0.5, 0.05));
    expect(middle.stretch, greaterThan(1.1));
    expect(middle.squash, lessThan(1));
    expect(middle.dropScale, greaterThan(0));
    expect(middle.dropPosition, lessThan(middle.position));
  });

  test('is continuous', () {
    TravelFrame last = travel(1, -1, 0);
    for (var i = 1; i <= 1000; i++) {
      final TravelFrame next = travel(1, -1, i / 1000);
      expect((next.position - last.position).abs(), lessThan(0.02));
      expect((next.stretch - last.stretch).abs(), lessThan(0.02));
      expect((next.squash - last.squash).abs(), lessThan(0.02));
      expect((next.dropScale - last.dropScale).abs(), lessThan(0.02));
      last = next;
    }
  });

  test('going nowhere is rest', () {
    expect(travel(1, 1, 0.5).stretch, 1);
  });
}
