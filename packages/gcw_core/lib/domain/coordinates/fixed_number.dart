/// Zahlen mit fester Schreibweise für Koordinaten, Peilungen, Entfernungen.
library;

/// Feste Schreibweise: mindestens [integers] Stellen vor dem Punkt, danach
/// [min] bis [max] ohne überflüssige Nullen.
String formatFixed(
  double value, {
  required int integers,
  required int min,
  required int max,
}) {
  var text = value.abs().toStringAsFixed(max);
  final keep = text.indexOf('.') + 1 + min;
  var end = text.length;
  while (end > keep && text[end - 1] == '0') {
    end--;
  }
  text = text.substring(0, end).padLeft(integers + 1 + end - keep + min, '0');
  final zero = !text.contains(RegExp('[1-9]'));
  return value < 0 && !zero ? '-$text' : text;
}
