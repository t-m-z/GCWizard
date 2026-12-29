import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/science_and_technology/velocity_acceleration/logic/velocity_acceleration.dart';

void main() {
  group("VelocityAcceleration:", () {
    test('constant velocity', () {
      expect(velocity(time: 10, distance: 200), 20);
      expect(distance(time: 10, velocity: 20), 200);
      expect(time(distance: 200, velocity: 20), 10);
      expect(velocity(time: 0, distance: 200), isNaN);
    });

    test('constant acceleration', () {
      expect(velocity(time: 10, acceleration: 2), 20);
      expect(distance(time: 10, acceleration: 2), 100);
      expect(time(distance: 100, acceleration: 2), 10);
      expect(acceleration(time: 10, velocity: 20), 2);
      expect(acceleration(time: 10, distance: 100), 2);
    });
  });
}
