/// Farbwerte (ARC-027).
library;

import 'dart:math';

/// Eine Farbe aus Rot, Grün und Blau, je 0 bis 255.
extension type const RgbColor._(({int red, int green, int blue}) _parts) {
  const RgbColor(int red, int green, int blue)
    : this._((red: red, green: green, blue: blue));

  int get red => _parts.red;
  int get green => _parts.green;
  int get blue => _parts.blue;

  /// Deckende Farbe für Zeichnungen.
  int get argb => 0xFF000000 + red * 0x10000 + green * 0x100 + blue;

  /// Zum Beispiel `#FF8000`.
  String get hex =>
      '#${[red, green, blue].map((part) => part.toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

  String get rgb => '$red, $green, $blue';

  /// Cyan, Magenta, Gelb und Schwarz in ganzen Prozent, ohne Farbprofil.
  String get cmyk {
    final parts = [
      for (final part in [red, green, blue]) 1 - part / 255,
    ];
    final key = parts.reduce(min);
    return [
      for (final part in parts) key == 1 ? 0.0 : (part - key) / (1 - key),
      key,
    ].map((part) => '${(part * 100).round()}').join(', ');
  }
}
