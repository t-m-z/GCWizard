import "package:flutter_test/flutter_test.dart";
import 'package:gc_wizard/tools/science_and_technology/ballistics/logic/ballistics.dart';

void main() {
  // https://www.rechner.club/physik/schiefer-wurf-berechnen
  group("ballistics.calculate:", () {
    List<Map<String, Object?>> _inputsToExpected = [
      {
        'velocity': 0.0,
        'angle': 0.0,
        'height': 0.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.NONE,
        'mass': 0.0,
        'diameter': 0.0,
        'density': 0.0,
        'dragcoefficient': 0.0,
        'duration': 0.0,
        'distance': 0.0,
        'expectedOutput': OutputBallistics(Time: 0.0, maxHeight: 0.0, Distance: 0.0, maxSpeed: 0.0, Speed: 0.0, Angle: 0.0)
      },
      {
        'velocity': 10.0,
        'angle': 60.0,
        'height': 2.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.NONE,
        'mass': 0.0,
        'diameter': 0.0,
        'density': 0.0,
        'duration': 0.0,
        'distance': 0.0,
        'dragcoefficient': 0.0,
        'expectedOutput': OutputBallistics(Time: 1.9723308267639443, maxHeight: 5.822629969418959, Distance: 9.861654133819723, maxSpeed: 11.8, Speed: 10.0, Angle: 0.0)
      },
      {
        'velocity': 0.0,
        'angle': 0.0,
        'height': 0.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.NEWTON,
        'mass': 0.0,
        'diameter': 0.0,
        'density': 0.0,
        'dragcoefficient': 0.0,
        'expectedOutput': OutputBallistics(Time: 0.0, maxHeight: 0.0, Distance: 0.0, maxSpeed: 0.0, Speed: 0.0, Angle: 0.0)
      },
    ];

    for (var elem in _inputsToExpected) {
      test(
          'velocity: ${elem['velocity']}, angle: ${elem['angle']}, height: ${elem['height']}, acceleration: ${elem['acceleration']}, '
          'acceleration: ${elem['acceleration']}, duration: ${elem['duration']}, distance: ${elem['distance']}', () {
        OutputBallistics _actual = OutputBallistics(Time: 0, maxHeight: 0, Distance: 0, maxSpeed: 0, Speed: 0.0, Angle: 0.0);
        switch (elem['drag']) {
          case AIR_RESISTANCE.NONE:
            _actual = calculateBallisticsNoDrag(
                velocity: elem['velocity'] as double,
                angle: elem['angle'] as double,
                acceleration: elem['acceleration'] as double,
                startHeight: elem['height'] as double,
                duration: elem['duration'] as double,
                distance: elem['distance'] as double,
                dataMode: BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION);
            break;
          case AIR_RESISTANCE.NEWTON:
            _actual = calculateBallisticsNewton(
              V0: elem['velocity'] as double,
              Winkel: elem['angle'] as double,
              g: elem['acceleration'] as double,
              startHeight: elem['height'] as double,
              Masse: elem['mass'] as double,
              a: elem['diameter'] as double,
              cw: elem['dragcoefficient'] as double,
              rho: elem['density'] as double,
              dataMode: BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION,
            );
            break;
        }
        expect(_actual.Distance, (elem['expectedOutput'] as OutputBallistics).Distance);
        expect(_actual.Time, (elem['expectedOutput'] as OutputBallistics).Time);
        expect(_actual.maxHeight, (elem['expectedOutput'] as OutputBallistics).maxHeight);
        expect(_actual.maxSpeed, (elem['expectedOutput'] as OutputBallistics).maxSpeed);
        expect(_actual.Speed, (elem['expectedOutput'] as OutputBallistics).Speed);
      });
    }
  });

  group("ballistics with start height:", () {
    OutputBallistics noDrag(BALLISTICS_DATA_MODE mode, OutputBallistics flight, double height) =>
        calculateBallisticsNoDrag(
            dataMode: mode,
            velocity: flight.Speed,
            angle: flight.Angle,
            acceleration: 9.81,
            startHeight: height,
            duration: flight.Time,
            distance: flight.Distance);

    for (var height in [0.0, 2.0, 50.0]) {
      for (var angle in [-20.0, 10.0, 20.0]) {
        if (height == 0 && angle < 0) continue;
        var flight = calculateBallisticsNoDrag(
            dataMode: BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION,
            velocity: 17,
            angle: angle,
            acceleration: 9.81,
            startHeight: height,
            duration: 0,
            distance: 0);
        for (var mode in BALLISTICS_DATA_MODE.values) {
          test('height: $height, angle: $angle, mode: $mode', () {
            // every pair of values belongs to the same flight
            var actual = noDrag(mode, flight, height);
            expect(actual.Time, closeTo(flight.Time, 1e-9));
            expect(actual.Distance, closeTo(flight.Distance, 1e-9));
            expect(actual.Speed, closeTo(17, 1e-9));
            expect(actual.Angle, closeTo(angle, 1e-9));
          });
        }
      }
    }

    OutputBallistics newton(double angle, double height, double cw) => calculateBallisticsNewton(
        V0: 30,
        Winkel: angle,
        g: 9.81,
        startHeight: height,
        Masse: 0.43,
        a: 0.22,
        cw: cw,
        rho: 1.2,
        dataMode: BALLISTICS_DATA_MODE.ANGLE_VELOCITY_TO_DISTANCE_DURATION);

    test('Newton: downwards', () {
      // the ground is height / velocity away, the drag brakes only a little
      var actual = newton(-90, 3, 0.47);
      expect(actual.Time, closeTo(0.1, 0.005));
      expect(actual.maxHeight, 3);
      expect(actual.maxSpeed, inInclusiveRange(30, 31));
    });

    test('Newton: almost no drag', () {
      var actual = newton(40, 20, 1e-7), expected = newton(40, 20, 0);
      expect(actual.Time, closeTo(expected.Time, 1e-4));
      expect(actual.Distance, closeTo(expected.Distance, 1e-3));
      expect(actual.maxHeight, closeTo(expected.maxHeight, 1e-3));
      expect(actual.maxSpeed, closeTo(expected.maxSpeed, 1e-3));
    });
  });
}
