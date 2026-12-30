/// Farbwerte eines Bildes ändern.
///
/// Quellen:
/// https://www.dfstudios.co.uk/articles/programming/image-programming-algorithms/
/// und für die Sättigung
/// https://www.pocketmagic.net/enhance-saturation-in-images-programatically/
library;

import 'dart:math';
import 'dart:typed_data';

/// Was sich ändert. Neutral sind 1 bei [exposure] und [gamma], sonst 0.
typedef Adjustment = ({
  bool invert,
  bool grayscale,
  double brightness,
  double exposure,
  double saturation,
  double contrast,
  double gamma,
  double hue,
  double red,
  double green,
  double blue,
});

double _limit(double value) => value.clamp(0.0, 255.0);

/// Ändert [data] (Rot, Grün, Blau, Deckkraft je Punkt) von Punkt [from] bis vor
/// Punkt [to]. Die Reihenfolge der Schritte ist die der alten App.
void adjust(Uint8List data, int from, int to, Adjustment a) {
  final before = [
    for (final offset in [a.red, a.green, a.blue])
      Float64List.fromList([
        for (var v = 0; v < 256; v++)
          _limit(
            _limit(_limit(v + offset) + a.brightness) *
                (a.exposure > 1 ? 3 * (a.exposure - 1) + 1 : a.exposure),
          ),
      ]),
  ];
  final contrast = 259 * (a.contrast + 255) / 255 / (259 - a.contrast);
  double after(double value) {
    if (a.contrast != 0) value = _limit(contrast * (value - 128) + 128);
    if (a.gamma != 1) value = _limit(255 * pow(value / 255, 1 / a.gamma) * 1.0);
    return a.invert ? 255 - value : value;
  }

  final colored = a.saturation != 0 || a.hue != 0;
  // Ohne Sättigung und Farbton hängt jeder Farbwert nur von sich selbst ab.
  final direct = colored
      ? null
      : [
          for (final table in before)
            Float64List.fromList([for (final value in table) after(value)]),
        ];
  final strength = _strength(a.saturation);
  for (var i = from * 4; i < to * 4; i += 4) {
    double r, g, b;
    if (direct != null) {
      r = direct[0][data[i]];
      g = direct[1][data[i + 1]];
      b = direct[2][data[i + 2]];
    } else {
      (r, g, b) = _hueSaturation(
        before[0][data[i]],
        before[1][data[i + 1]],
        before[2][data[i + 2]],
        a.hue,
        strength,
      );
      r = after(r);
      g = after(g);
      b = after(b);
    }
    if (a.grayscale) r = g = b = 0.299 * r + 0.587 * g + 0.114 * b;
    data[i] = r.round();
    data[i + 1] = g.round();
    data[i + 2] = b.round();
  }
}

/// Erst langsam, dann immer schneller: 1 bei 50 %, 51 bei 75 %, 600 bei 100 %.
double _strength(double saturation) => switch (saturation) {
  <= 0 => saturation,
  <= 0.5 => saturation * 2,
  <= 0.75 => (saturation - 0.5) * 200 + 1,
  _ => (saturation - 0.75) * 2000 + 100,
};

/// Ändert Farbton und Sättigung im HSL-Farbraum:
/// https://en.wikipedia.org/wiki/HSL_and_HSV
(double, double, double) _hueSaturation(
  double r,
  double g,
  double b,
  double turn,
  double strength,
) {
  final high = max(r, max(g, b)), low = min(r, min(g, b));
  final chroma = high - low;
  if (chroma == 0) return (r, g, b); // Grau hat keinen Farbton
  final hue = high == r
      ? (g - b) / chroma % 6
      : high == g
      ? (b - r) / chroma + 2
      : (r - g) / chroma + 4;
  final lightness = (high + low) / 510;
  final width = 1 - (2 * lightness - 1).abs();
  final old = chroma / 255 / width;
  final saturation =
      (strength > 0 ? old + strength * (1 - old) * old : old + strength * old)
          .clamp(0.0, 1.0);
  final sector = (hue + turn / 60) % 6;
  final c = width * saturation * 255, x = c * (1 - (sector % 2 - 1).abs());
  final base = lightness * 255 - c / 2;
  final (red, green, blue) = switch (sector) {
    < 1 => (c, x, 0.0),
    < 2 => (x, c, 0.0),
    < 3 => (0.0, c, x),
    < 4 => (0.0, x, c),
    < 5 => (x, 0.0, c),
    _ => (c, 0.0, x),
  };
  return (_limit(red + base), _limit(green + base), _limit(blue + base));
}
