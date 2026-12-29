/// Schiefer Wurf, mit und ohne Luftwiderstand. Alle Werte in SI-Einheiten,
/// Winkel in Grad.
library;

import 'dart:math';

/// Ein Flug von der Starthöhe bis zum Boden (Höhe 0).
typedef Flight = ({
  double angle,
  double velocity,
  double duration,
  double distance,
  double maxHeight,
  double maxVelocity,
});

/// Bremsende Beschleunigung geteilt durch das Quadrat der Geschwindigkeit.
double dragFactor({
  required double mass,
  required double diameter,
  required double coefficient,
  required double density,
}) => density * coefficient * pi * diameter * diameter / 8 / mass;

/// Flug ohne Luftwiderstand.
Flight flight(double angle, double velocity, double gravity, double height) {
  final (vx, vy) = _split(angle, velocity);
  final landing = sqrt(vy * vy + 2 * gravity * height);
  final duration = (vy + landing) / gravity;
  return (
    angle: angle,
    velocity: velocity,
    duration: duration,
    distance: vx * duration,
    maxHeight: height + (vy > 0 ? vy * vy / 2 / gravity : 0),
    maxVelocity: sqrt(vx * vx + landing * landing),
  );
}

/// Winkel und Geschwindigkeit zu zwei der vier Größen; leer, wenn es keine
/// gibt. Eine Entfernung lässt sich flach und steil erreichen, das sind zwei.
List<(double angle, double velocity)> launches({
  double? angle,
  double? velocity,
  double? duration,
  double? distance,
  required double gravity,
  required double height,
}) {
  // Geschwindigkeit nach oben, damit der Flug [t] Sekunden dauert.
  double up(double t) => gravity * t / 2 - height / t;
  final found = switch ((angle, velocity, duration, distance)) {
    (final a?, final v?, _, _) => [(a, v)],
    (final a?, _, final t?, _) => [(a, up(t) / sin(a * pi / 180))],
    (final a?, _, _, final x?) => [
      (
        a,
        x /
            cos(a * pi / 180) *
            sqrt(gravity / 2 / (height + x * tan(a * pi / 180))),
      ),
    ],
    (_, _, final t?, final x?) => [
      (atan2(up(t), x / t) * 180 / pi, sqrt(up(t) * up(t) + x * x / t / t)),
    ],
    (_, final v?, final t?, _) => [(asin(up(t) / v) * 180 / pi, v)],
    (_, final v?, _, final x?) => _anglesFor(v, x, gravity, height),
    _ => const <(double, double)>[],
  };
  return [
    for (final (a, v) in found)
      if (a.isFinite && v.isFinite && v >= 0) (a, v),
  ];
}

List<(double, double)> _anglesFor(
  double velocity,
  double distance,
  double gravity,
  double height,
) {
  // Quadratische Gleichung für den Tangens des Winkels.
  final drop = gravity * distance * distance / 2 / velocity / velocity;
  final root = distance * distance - 4 * drop * (drop - height);
  if (!(root >= 0)) return const [];
  double angle(double sign) =>
      atan((distance + sign * sqrt(root)) / 2 / drop) * 180 / pi;
  final (flat, steep) = (angle(-1), angle(1));
  return [(flat, velocity), if (steep - flat > 1e-6) (steep, velocity)];
}

/// Flug mit dem Luftwiderstand nach Newton: Er wächst mit dem Quadrat der
/// Geschwindigkeit und wirkt gegen die Flugrichtung. `null`, wenn der Flug zu
/// lange dauert, um ihn zu berechnen.
Flight? flightWithDrag(
  double angle,
  double velocity,
  double gravity,
  double height,
  double drag,
) {
  final (vx, vy) = _split(angle, velocity);
  _State at(_State s, _State d, double t) => (
    x: s.x + d.x * t,
    y: s.y + d.y * t,
    vx: s.vx + d.vx * t,
    vy: s.vy + d.vy * t,
  );
  _State slope(_State s) {
    final brake = drag * sqrt(s.vx * s.vx + s.vy * s.vy);
    return (x: s.vx, y: s.vy, vx: -brake * s.vx, vy: -gravity - brake * s.vy);
  }

  // Ein Schritt nach Runge-Kutta.
  _State step(_State s, double t) {
    final k1 = slope(s);
    final k2 = slope(at(s, k1, t / 2));
    final k3 = slope(at(s, k2, t / 2));
    final k4 = slope(at(s, k3, t));
    return (
      x: s.x + (k1.x + 2 * k2.x + 2 * k3.x + k4.x) * t / 6,
      y: s.y + (k1.y + 2 * k2.y + 2 * k3.y + k4.y) * t / 6,
      vx: s.vx + (k1.vx + 2 * k2.vx + 2 * k3.vx + k4.vx) * t / 6,
      vy: s.vy + (k1.vy + 2 * k2.vy + 2 * k3.vy + k4.vy) * t / 6,
    );
  }

  // Der Punkt im Schritt, an dem [value] unter 0 fällt.
  double crossing(_State s, double t, double Function(_State) value) {
    var (low, high) = (0.0, t);
    for (var i = 0; i < 60; i++) {
      final middle = (low + high) / 2;
      value(step(s, middle)) > 0 ? low = middle : high = middle;
    }
    return high;
  }

  final longest = flight(angle, velocity, gravity, height).duration / 1000;
  var state = (x: 0.0, y: height, vx: vx, vy: vy);
  var (time, top) = (0.0, height);
  if (longest == 0) return flight(angle, velocity, gravity, height);
  for (var i = 0; i < 1000000; i++) {
    final speed = sqrt(state.vx * state.vx + state.vy * state.vy);
    final size = min(longest, 0.02 / (drag * speed + sqrt(drag * gravity)));
    final next = step(state, size);
    if (state.vy > 0 && next.vy <= 0) {
      top = step(state, crossing(state, size, (s) => s.vy)).y;
    }
    if (next.y <= 0 && next.vy < 0) {
      final last = crossing(state, size, (s) => s.y);
      final landing = step(state, last);
      return (
        angle: angle,
        velocity: velocity,
        duration: time + last,
        distance: landing.x,
        maxHeight: top,
        // Unterwegs ist das Geschoss nie schneller als am Anfang oder Ende.
        maxVelocity: max(
          velocity,
          sqrt(landing.vx * landing.vx + landing.vy * landing.vy),
        ),
      );
    }
    state = next;
    time += size;
  }
  return null;
}

typedef _State = ({double x, double y, double vx, double vy});

/// Wie [flightWithDrag], aber mit dem Luftwiderstand waagerecht und senkrecht
/// getrennt. Das ist eine Näherung, die das Geschoss zu wenig bremst; so
/// rechnete die alte App.
Flight flightWithSeparateDrag(
  double angle,
  double velocity,
  double gravity,
  double height,
  double drag,
) {
  final (vx, vy) = _split(angle, velocity);
  // Geschwindigkeit, bei der Luftwiderstand und Gewicht gleich groß sind.
  final limit = sqrt(gravity / drag);
  final scale = limit * limit / gravity;
  final rising = max(0.0, vy);
  final top = height + scale / 2 * log(1 + pow(rising / limit, 2));
  // Senkrecht nach unten, erst am Scheitel oder Anfang, dann am Boden.
  final start = max(0.0, -vy) / limit;
  final end = sqrt(1 + (start * start - 1) * exp(-2 * top / scale));
  final duration =
      limit /
      gravity *
      (atan(rising / limit) + log((1 + end) / (1 + start)) + top / scale);
  final down = limit * end;
  final forward = vx / (1 + drag * vx * duration);
  return (
    angle: angle,
    velocity: velocity,
    duration: duration,
    distance: log(1 + drag * vx * duration) / drag,
    maxHeight: top,
    maxVelocity: max(velocity, sqrt(down * down + forward * forward)),
  );
}

(double, double) _split(double angle, double velocity) =>
    (velocity * cos(angle * pi / 180), velocity * sin(angle * pi / 180));
