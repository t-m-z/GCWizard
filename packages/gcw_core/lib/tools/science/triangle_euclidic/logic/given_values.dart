/// Dreieck aus drei Seiten oder Winkeln.
///
/// https://www.arndt-bruenner.de/mathe/scripts/Dreiecksberechnung.htm
library;

import 'dart:math';

import 'triangle.dart';

/// Alle Dreiecke zu drei Angaben, Winkel in Grad. Es sind zwei, wenn der Winkel
/// der kürzeren von zwei Seiten gegenüberliegt. Mindestens eine Angabe muss eine
/// Seite sein. A liegt im Nullpunkt, B rechts davon und C darüber.
List<Triangle> trianglesOf({
  double? a,
  double? b,
  double? c,
  double? alpha,
  double? beta,
  double? gamma,
}) {
  final sides = [a, b, c];
  final angles = [
    for (final angle in [alpha, beta, gamma])
      if (angle == null) null else angle * pi / 180,
  ];
  if ([...sides, ...angles].nonNulls.any((v) => !(v > 0) || !v.isFinite)) {
    return const [];
  }
  final known = angles.nonNulls.toList();
  if (known.length == 2) {
    // Der dritte Winkel steht fest, der Rest folgt aus dem Sinussatz.
    final last = pi - known[0] - known[1];
    if (last < 1e-12) return const [];
    final all = [for (final angle in angles) angle ?? last];
    final i = sides.indexWhere((side) => side != null);
    final ratio = sides[i]! / sin(all[i]);
    return _placed([for (final angle in all) ratio * sin(angle)]);
  }
  if (known.isEmpty) {
    final [p, q, r] = sides.nonNulls.toList();
    return p + q > r && q + r > p && r + p > q ? _placed([p, q, r]) : const [];
  }
  // Zwei Seiten und ein Winkel: Kosinussatz.
  final angle = known.single;
  if (angle >= pi) return const [];
  final at = angles.indexOf(angle), next = (at + 1) % 3, last = (at + 2) % 3;
  List<Triangle> withSides(double opposite, double p, double q) {
    final all = List.filled(3, 0.0);
    all[at] = opposite;
    all[next] = p;
    all[last] = q;
    return _placed(all);
  }

  if (sides[at] == null) {
    final p = sides[next]!, q = sides[last]!;
    return withSides(sqrt(p * p + q * q - 2 * p * q * cos(angle)), p, q);
  }
  // Der Winkel liegt einer der Seiten gegenüber: x² − 2·x·p·cos + p² = o².
  final opposite = sides[at]!;
  final unknown = sides[next] == null ? next : last;
  final p = sides[unknown == next ? last : next]!;
  final half = p * cos(angle), height = p * sin(angle);
  var root = opposite * opposite - height * height;
  if (root.abs() <= 1e-12 * opposite * opposite) root = 0;
  if (root < 0) return const [];
  return [
    for (final x in {half + sqrt(root), half - sqrt(root)})
      if (x > 1e-12 * p)
        ...unknown == next
            ? withSides(opposite, x, p)
            : withSides(opposite, p, x),
  ];
}

List<Triangle> _placed(List<double> sides) {
  final [a, b, c] = sides;
  final x = (b * b + c * c - a * a) / (2 * c);
  final y = sqrt(max(0, b * b - x * x));
  return [?Triangle.of((0, 0), (c, 0), (x, y))];
}
