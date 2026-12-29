/// Zeichnung als Daten (COMP-012, ADR-0015).
///
/// Ein Tool beschreibt hier, **was** zu sehen ist; gezeichnet wird in der App
/// von `GcwPainter`. Darum lässt sich eine Zeichnung samt Trefferzonen ohne
/// Flutter testen. Weitere Formen (Raster, Text, Linien) kommen dazu, sobald
/// ein Tool sie braucht.
library;

/// Rolle einer Form. Die Farbe dazu kennt nur die App.
enum PainterTone { active, inactive }

/// Eine Form in den Koordinaten ihrer Szene.
sealed class PainterShape {
  /// Name der Trefferzone. `null` heißt: nicht antippbar.
  final String? id;
  final PainterTone tone;

  /// Eigene Farbe (ARGB) statt der Farbe zu [tone], wenn sie zum Inhalt gehört,
  /// zum Beispiel ein farbiger Stein.
  final int? color;
  const PainterShape({this.id, this.tone = PainterTone.active, this.color});

  /// Liegt der Punkt in der Form?
  bool contains(double x, double y);

  /// Dieselbe Form, in einer Szene dieser Größe auf den Kopf gestellt.
  PainterShape upsideDown(double width, double height);
}

/// Gefüllte Fläche; der letzte Punkt schließt an den ersten an.
final class PainterPolygon extends PainterShape {
  final List<(double, double)> points;
  const PainterPolygon(this.points, {super.id, super.tone, super.color});

  @override
  bool contains(double x, double y) {
    // Strahl nach rechts: Eine ungerade Zahl gekreuzter Kanten heißt innen.
    var inside = false;
    var (previousX, previousY) = points.last;
    for (final (pointX, pointY) in points) {
      if ((pointY > y) != (previousY > y) &&
          x <
              (previousX - pointX) * (y - pointY) / (previousY - pointY) +
                  pointX) {
        inside = !inside;
      }
      (previousX, previousY) = (pointX, pointY);
    }
    return inside;
  }

  @override
  PainterPolygon upsideDown(double width, double height) => PainterPolygon(
    [for (final (x, y) in points) (width - x, height - y)],
    id: id,
    tone: tone,
    color: color,
  );
}

/// Gefüllter Kreis.
final class PainterCircle extends PainterShape {
  final double x, y, radius;
  const PainterCircle(
    this.x,
    this.y,
    this.radius, {
    super.id,
    super.tone,
    super.color,
  });

  @override
  bool contains(double x, double y) {
    final dx = x - this.x, dy = y - this.y;
    return dx * dx + dy * dy <= radius * radius;
  }

  @override
  PainterCircle upsideDown(double width, double height) => PainterCircle(
    width - x,
    height - y,
    radius,
    id: id,
    tone: tone,
    color: color,
  );
}

/// Zeichnung mit eigenem Maß; die App skaliert sie auf den Platz.
final class PainterScene {
  final double width, height;

  /// Spätere Formen liegen über früheren.
  final List<PainterShape> shapes;
  const PainterScene(this.width, this.height, this.shapes);

  /// Um 180 Grad gedreht.
  PainterScene upsideDown() => PainterScene(width, height, [
    for (final shape in shapes) shape.upsideDown(width, height),
  ]);

  /// Name der obersten antippbaren Form an diesem Punkt.
  String? hitTest(double x, double y) {
    for (final shape in shapes.reversed) {
      if (shape.id != null && shape.contains(x, y)) return shape.id;
    }
    return null;
  }
}
