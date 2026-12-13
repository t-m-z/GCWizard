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

      // """Unabhängige Referenzwerte für die Dart-Tests.
      //
      // Integriert die Bewegungsgleichungen
      //     m*x'' = -k*x'
      //     m*y'' = -k*y' - m*g,   k = 0.5*cw*rho*A
      // numerisch mit SciPy (DOP853, Event bei y = 0), ohne die analytische Lösung zu nutzen.
      //
      // Aufruf:  python3 tool/reference_values.py
      // """
      // import math
      //
      // import numpy as np
      // from scipy.integrate import solve_ivp
      //
      // CASES = [
      //     # name,               v0,   angle, g,     h0,  m,     A,     cw,   rho
      //     ("leichter Ball",     20.0, 45.0, 9.81,  0.0, 0.01,  0.01,  1.0,  1.2),
      //     ("Starthöhe 10 m",    15.0, 20.0, 9.81, 10.0, 0.05,  0.02,  0.8,  1.2),
      //     ("flacher Wurf",      30.0, 10.0, 9.81,  2.0, 0.2,   0.005, 0.47, 1.225),
      //     ("schräg nach unten", 10.0, -20.0, 9.81, 25.0, 0.02, 0.01,  1.2,  1.2),
      //     ("Mond",              20.0, 60.0, 1.62,  0.0, 0.01,  0.01,  1.0,  1.2),
      // ]
      //
      //
      // def simulate(v0, angle, g, h0, m, A, cw, rho):
      //     k = 0.5 * cw * rho * A
      //     a = math.radians(angle)
      //
      //     def rhs(_, s):
      //         x, y, vx, vy = s
      //         return [vx, vy, -k / m * vx, -k / m * vy - g]
      //
      //     def ground(_, s):
      //         return s[1]
      //
      //     ground.terminal = True
      //     ground.direction = -1
      //
      //     sol = solve_ivp(rhs, (0, 1e4), [0, h0, v0 * math.cos(a), v0 * math.sin(a)],
      //                     method="DOP853", events=ground, rtol=1e-12, atol=1e-12, dense_output=True)
      //     t_land = sol.t_events[0][0]
      //     x, _, vx, vy = sol.y_events[0][0]
      //     ts = np.linspace(0, t_land, 20001)
      //     ys = sol.sol(ts)
      //     max_h = ys[1].max()
      //     max_v = np.hypot(ys[2], ys[3]).max()
      //     return t_land, x, max_h, max_v
      //
      //
      // for name, *p in CASES:
      //     t, d, h, vmax = simulate(*p)
      //     print(f"{name:18s} {p}  Time={t:.9f}  Distance={d:.9f}  maxHeight={h:.9f}  maxSpeed={vmax:.9f}")
      {
        'velocity': 0.0,
        'angle': 0.0,
        'height': 0.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.STOKES,
        'mass': 0.0,
        'diameter': 0.0,
        'density': 0.0,
        'dragcoefficient': 0.0,
        'expectedOutput': OutputBallistics(Time: 0.0, maxHeight: 0.0, Distance: 0.0, maxSpeed: 0.0, Speed: 0.0, Angle: 0.0)
      },

      {
        'velocity': 20.0,
        'angle': 45.0,
        'height': 0.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.STOKES,
        'mass': 0.01,
        'diameter': 0.01,
        'density': 1.2,
        'dragcoefficient': 1.0,
        'expectedOutput': OutputBallistics(Time: 2.348911528, maxHeight: 6.586911378, Distance: 17.811954266, maxSpeed: 20.0, Speed: 20.0, Angle: 45.0)
      },
      {
        'velocity': 15.0,
        'angle': 20.0,
        'height': 10.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.STOKES,
        'mass': 0.05,
        'diameter': 0.02,
        'density': 1.2,
        'dragcoefficient': 0.8,
        'expectedOutput': OutputBallistics(Time: 2.090484945, maxHeight: 11.257950569, Distance: 24.270479758, maxSpeed: 16.435579102, Speed: 15.0, Angle: 20.0)
      },
      {
        'velocity': 30.0,
        'angle': 10.0,
        'height': 2.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.STOKES,
        'mass': 0.2,
        'diameter': 0.005,
        'density': 1.225,
        'dragcoefficient': 0.47,
        'expectedOutput': OutputBallistics(Time: 1.360926452, maxHeight: 3.379682653, Distance: 40.011264278, maxSpeed: 30.364047778, Speed: 30.0, Angle: 10.0)
      },
      {
        'velocity': 10.0,
        'angle': -20.0,
        'height': 25.0,
        'acceleration': 9.81,
        'drag': AIR_RESISTANCE.STOKES,
        'mass': 0.02,
        'diameter': 0.01,
        'density': 1.2,
        'dragcoefficient': 1.2,
        'expectedOutput': OutputBallistics(Time: 2.276020194, maxHeight: 25.0, Distance: 14.598897053, maxSpeed: 17.252382646, Speed: 10.0, Angle: -20.0)
      },
      {
        'velocity': 20.0,
        'angle': 60.0,
        'height': 0.0,
        'acceleration': 1.62,
        'drag': AIR_RESISTANCE.STOKES,
        'mass': 0.01,
        'diameter': 0.01,
        'density': 1.2,
        'dragcoefficient': 1.0,
        'expectedOutput': OutputBallistics(Time: 12.350863287, maxHeight: 19.851739243, Distance: 16.656585711, maxSpeed: 20.0, Speed: 20.0, Angle: 60.0)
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
          case AIR_RESISTANCE.STOKES:
            _actual = calculateBallisticsStokes(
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
        expect(_actual.Distance, closeTo((elem['expectedOutput'] as OutputBallistics).Distance, 1e-6),);
        expect(_actual.Time, closeTo((elem['expectedOutput'] as OutputBallistics).Time, 1e-6),);
        expect(_actual.maxHeight, closeTo((elem['expectedOutput'] as OutputBallistics).maxHeight, 1e-6),);
        expect(_actual.maxSpeed, closeTo((elem['expectedOutput'] as OutputBallistics).maxSpeed, 1e-6),);
        expect(_actual.Speed, closeTo((elem['expectedOutput'] as OutputBallistics).Speed, 1e-6),);
      });
    }
  });
}
