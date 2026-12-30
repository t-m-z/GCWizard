/// Ebenes Dreieck: Größen, besondere Punkte und Kreise.
///
/// Die Punkte X1 bis X22 stehen in der „Encyclopedia of Triangle Centers“ von
/// Clark Kimberling, hier mit ihren baryzentrischen Koordinaten ohne Nenner.
/// So gibt es sie auch beim rechtwinkligen Dreieck, wo manche Kehrwerte
/// unendlich wären.
library;

import 'dart:math';

typedef Point = (double x, double y);
typedef Circle = ({Point center, double radius});

/// Ein Wert je Ecke oder je gegenüberliegender Seite: A/a, B/b, C/c.
typedef Triple<T> = (T, T, T);

/// Ab hier gelten zwei Längen als gleich, im Verhältnis zur längeren.
const _tolerance = 1e-9;

bool _same(double p, double q) =>
    (p - q).abs() <= _tolerance * max(p.abs(), q.abs());

double distanceOf(Point p, Point q) {
  final dx = p.$1 - q.$1, dy = p.$2 - q.$2;
  return sqrt(dx * dx + dy * dy);
}

/// Punkt auf der Strecke von [p] nach [q]; bei [part] 0 ist es [p].
Point _between(Point p, Point q, double part) =>
    (p.$1 + (q.$1 - p.$1) * part, p.$2 + (q.$2 - p.$2) * part);

/// Fußpunkt des Lots von [p] auf die Gerade durch [q] und [r].
Point _foot(Point p, Point q, Point r) {
  final dx = r.$1 - q.$1, dy = r.$2 - q.$2;
  return _between(
    q,
    r,
    ((p.$1 - q.$1) * dx + (p.$2 - q.$2) * dy) / (dx * dx + dy * dy),
  );
}

final class Triangle {
  final Triple<Point> corners;

  /// Seiten a, b und c, je gegenüber der Ecke.
  final double a, b, c;

  /// Doppelter Flächeninhalt.
  final double _s;

  const Triangle._(this.corners, this.a, this.b, this.c, this._s);

  /// `null`, wenn die Ecken auf einer Geraden liegen oder zusammenfallen.
  static Triangle? of(Point p, Point q, Point r) {
    final a = distanceOf(q, r), b = distanceOf(p, r), c = distanceOf(p, q);
    final double_ =
        ((q.$1 - p.$1) * (r.$2 - p.$2) - (q.$2 - p.$2) * (r.$1 - p.$1)).abs();
    final longest = max(a, max(b, c));
    if (!double_.isFinite || !(double_ > 1e-12 * longest * longest)) {
      return null;
    }
    return Triangle._((p, q, r), a, b, c, double_);
  }

  double get area => _s / 2;
  double get perimeter => a + b + c;

  // Conway-Schreibweise: S_A = (b² + c² − a²) / 2 = S · cot α.
  double get _sa => (b * b + c * c - a * a) / 2;
  double get _sb => (c * c + a * a - b * b) / 2;
  double get _sc => (a * a + b * b - c * c) / 2;

  /// Winkel bei A, B und C in Grad.
  Triple<double> get angles => (
    atan2(_s, _sa) * 180 / pi,
    atan2(_s, _sb) * 180 / pi,
    atan2(_s, _sc) * 180 / pi,
  );

  Triple<double> get altitudes => (_s / a, _s / b, _s / c);

  Triple<double> get medians {
    double length(double side, double p, double q) =>
        sqrt(2 * (p * p + q * q) - side * side) / 2;
    return (length(a, b, c), length(b, a, c), length(c, a, b));
  }

  Triple<double> get bisectors {
    double length(double side, double p, double q) =>
        sqrt(p * q * (1 - pow(side / (p + q), 2)));
    return (length(a, b, c), length(b, a, c), length(c, a, b));
  }

  bool get equilateral => _same(a, b) && _same(b, c);
  bool get isosceles => _same(a, b) || _same(b, c) || _same(a, c);

  /// Größter Winkel gegen 90 Grad: 0 heißt rechtwinklig, 1 stumpf, −1 spitz.
  int get widest {
    final longest = max(a, max(b, c));
    final squares = a * a + b * b + c * c - longest * longest;
    if (_same(squares, longest * longest)) return 0;
    return squares < longest * longest ? 1 : -1;
  }

  Triple<Point> get midpoints {
    final (p, q, r) = corners;
    return (_between(q, r, 0.5), _between(p, r, 0.5), _between(p, q, 0.5));
  }

  Triple<Point> get altitudeFeet {
    final (p, q, r) = corners;
    return (_foot(p, q, r), _foot(q, p, r), _foot(r, p, q));
  }

  /// `null`, wenn es den Punkt nicht gibt oder er im Unendlichen liegt.
  Point? _weighted(num u, num v, num w) {
    final sum = u + v + w;
    if (!sum.isFinite || sum.abs() <= 1e-12 * (u.abs() + v.abs() + w.abs())) {
      return null;
    }
    final (p, q, r) = corners;
    return (
      p.$1 + (v * (q.$1 - p.$1) + w * (r.$1 - p.$1)) / sum,
      p.$2 + (v * (q.$2 - p.$2) + w * (r.$2 - p.$2)) / sum,
    );
  }

  Circle get incircle => (center: _weighted(a, b, c)!, radius: _s / perimeter);

  Circle get circumcircle =>
      (center: _center(3)!, radius: a * b * c / (2 * _s));

  /// Feuerbach- oder Neun-Punkte-Kreis.
  Circle get ninePointCircle =>
      (center: _center(5)!, radius: a * b * c / (4 * _s));

  /// Ankreise an a, b und c.
  Triple<Circle> get excircles => (
    (center: _weighted(-a, b, c)!, radius: _s / (b + c - a)),
    (center: _weighted(a, -b, c)!, radius: _s / (a + c - b)),
    (center: _weighted(a, b, -c)!, radius: _s / (a + b - c)),
  );

  Triple<Point> get incircleTouches => _touches((incircle, incircle, incircle));
  Triple<Point> get excircleTouches => _touches(excircles);

  Triple<Point> _touches(Triple<Circle> circles) {
    final (p, q, r) = corners;
    return (
      _foot(circles.$1.center, q, r),
      _foot(circles.$2.center, r, p),
      _foot(circles.$3.center, p, q),
    );
  }

  /// Hier berührt der Feuerbachkreis die Ankreise.
  Triple<Point> get ninePointTouches {
    final nine = ninePointCircle;
    Point touch(Circle circle) => _between(
      circle.center,
      nine.center,
      circle.radius / (circle.radius + nine.radius),
    );
    final (p, q, r) = excircles;
    return (touch(p), touch(q), touch(r));
  }

  /// X1 bis X22; `null`, wo es den Punkt nicht gibt.
  List<Point?> get centers => [for (var n = 1; n <= 22; n++) _center(n)];

  Point? _center(int n) {
    // Beim gleichseitigen Dreieck wären diese drei 0 : 0.
    if (equilateral && const {11, 14, 16}.contains(n)) return null;
    // Zyklisch: [weight] bekommt die Seiten und S_A, S_B, S_C reihum.
    Point? cyclic(
      double Function(
        double a,
        double b,
        double c,
        double sa,
        double sb,
        double sc,
      )
      weight,
    ) => _weighted(
      weight(a, b, c, _sa, _sb, _sc),
      weight(b, c, a, _sb, _sc, _sa),
      weight(c, a, b, _sc, _sa, _sb),
    );
    // Die Punkte 1 / (S_A + t), etwa Fermat- und Napoleon-Punkte.
    Point? kiepert(double t) =>
        cyclic((a, b, c, sa, sb, sc) => (sb + t) * (sc + t));
    final root3 = sqrt(3);
    return switch (n) {
      1 => cyclic((a, b, c, sa, sb, sc) => a),
      2 => cyclic((a, b, c, sa, sb, sc) => 1),
      3 => cyclic((a, b, c, sa, sb, sc) => a * a * sa),
      4 => kiepert(0),
      5 => cyclic((a, b, c, sa, sb, sc) => _s * _s + sb * sc),
      6 => cyclic((a, b, c, sa, sb, sc) => a * a),
      7 => cyclic((a, b, c, sa, sb, sc) => (c + a - b) * (a + b - c)),
      8 => cyclic((a, b, c, sa, sb, sc) => b + c - a),
      9 => cyclic((a, b, c, sa, sb, sc) => a * (b + c - a)),
      10 => cyclic((a, b, c, sa, sb, sc) => b + c),
      11 => cyclic((a, b, c, sa, sb, sc) => (b + c - a) * (b - c) * (b - c)),
      12 => cyclic(
        (a, b, c, sa, sb, sc) => (b + c) * (b + c) * (c + a - b) * (a + b - c),
      ),
      13 => kiepert(_s / root3),
      14 => kiepert(-_s / root3),
      15 => cyclic((a, b, c, sa, sb, sc) => a * a * (root3 * sa + _s)),
      16 => cyclic((a, b, c, sa, sb, sc) => a * a * (root3 * sa - _s)),
      17 => kiepert(_s * root3),
      18 => kiepert(-_s * root3),
      19 => cyclic((a, b, c, sa, sb, sc) => a * sb * sc),
      20 => cyclic((a, b, c, sa, sb, sc) => sa * sb + sa * sc - sb * sc),
      21 => cyclic(
        (a, b, c, sa, sb, sc) => a * (b + c - a) * (a + b) * (a + c),
      ),
      22 => cyclic(
        (a, b, c, sa, sb, sc) => a * a * (pow(b, 4) + pow(c, 4) - pow(a, 4)),
      ),
      _ => null,
    };
  }
}
