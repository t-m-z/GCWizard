/// Farbräume (ARC-027).
///
/// Gerechnet wird mit Rot, Grün und Blau von 0 bis 1 und ohne Runden, damit bei
/// mehreren Umrechnungen nichts verloren geht.
library;

import 'dart:math';

import '../../src/result.dart';
import 'colors.dart';

/// Rot, Grün und Blau, je 0 bis 1.
typedef Rgb = ({double red, double green, double blue});

Rgb _clamped(double red, double green, double blue) => (
  red: red.clamp(0.0, 1.0),
  green: green.clamp(0.0, 1.0),
  blue: blue.clamp(0.0, 1.0),
);

extension RgbRounding on Rgb {
  /// Auf ganze Stufen von 0 bis 255 gerundet.
  RgbColor get rounded => RgbColor(
    (red * 255).round(),
    (green * 255).round(),
    (blue * 255).round(),
  );
}

extension RgbColorExact on RgbColor {
  Rgb get exact => (red: red / 255, green: green / 255, blue: blue / 255);
}

/// Ein Farbraum mit Zahlen. Werte und Grenzen stehen so, wie man sie eingibt und
/// liest, Anteile also in Prozent.
final class ColorSpace {
  const ColorSpace(this.id, this.ranges, this.toRgb, this.fromRgb);

  final String id;

  /// Kleinster und größter Wert je Teil.
  final List<(double, double)> ranges;
  final Rgb Function(List<double> parts) toRgb;
  final List<double> Function(Rgb color) fromRgb;
}

const _percent = (0.0, 100.0);
const _hue = (0.0, 360.0);

const List<ColorSpace> colorSpaces = [
  ColorSpace('rgb', [(0, 255), (0, 255), (0, 255)], _fromRgb255, _toRgb255),
  ColorSpace('hsv', [_hue, _percent, _percent], _fromHsv, _toHsv),
  ColorSpace('hsl', [_hue, _percent, _percent], _fromHsl, _toHsl),
  ColorSpace('hsi', [_hue, _percent, _percent], _fromHsi, _toHsi),
  ColorSpace(
    'cmyk',
    [_percent, _percent, _percent, _percent],
    _fromCmyk,
    _toCmyk,
  ),
  ColorSpace('cmy', [_percent, _percent, _percent], _fromCmy, _toCmy),
  ColorSpace(
    'yuv',
    [_percent, (-_uMax, _uMax), (-_vMax, _vMax)],
    _fromYuv,
    _toYuv,
  ),
  ColorSpace('ypbpr', [_percent, (-50, 50), (-50, 50)], _fromYPbPr, _toYPbPr),
  ColorSpace('ycbcr', [(16, 235), (16, 240), (16, 240)], _fromYCbCr, _toYCbCr),
  ColorSpace('yiq', [_percent, (-59.6, 59.6), (-52.3, 52.3)], _fromYiq, _toYiq),
];

ColorSpace colorSpaceById(String id) =>
    colorSpaces.firstWhere((space) => space.id == id);

Rgb _fromRgb255(List<double> p) => _clamped(p[0] / 255, p[1] / 255, p[2] / 255);
List<double> _toRgb255(Rgb c) => [c.red * 255, c.green * 255, c.blue * 255];

/// Farbton in Grad, dazu größter und kleinster Anteil.
({double hue, double high, double low}) _hueOf(Rgb c) {
  final high = max(max(c.red, c.green), c.blue);
  final low = min(min(c.red, c.green), c.blue);
  final chroma = high - low;
  final hue = chroma == 0
      ? 0.0
      : high == c.red
      ? 60 * ((c.green - c.blue) / chroma % 6)
      : high == c.green
      ? 60 * ((c.blue - c.red) / chroma + 2)
      : 60 * ((c.red - c.green) / chroma + 4);
  return (hue: hue, high: high, low: low);
}

/// Aus Farbton, Abstand zwischen größtem und kleinstem Anteil und dem kleinsten.
Rgb _fromHue(double hue, double chroma, double low) {
  final position = hue / 60 % 6;
  final middle = chroma * (1 - (position % 2 - 1).abs());
  final (red, green, blue) = switch (position.floor()) {
    0 => (chroma, middle, 0.0),
    1 => (middle, chroma, 0.0),
    2 => (0.0, chroma, middle),
    3 => (0.0, middle, chroma),
    4 => (middle, 0.0, chroma),
    _ => (chroma, 0.0, middle),
  };
  return _clamped(red + low, green + low, blue + low);
}

Rgb _fromHsv(List<double> p) {
  final value = p[2] / 100, chroma = value * p[1] / 100;
  return _fromHue(p[0], chroma, value - chroma);
}

List<double> _toHsv(Rgb c) {
  final (:hue, :high, :low) = _hueOf(c);
  return [hue, high == 0 ? 0 : (high - low) / high * 100, high * 100];
}

Rgb _fromHsl(List<double> p) {
  final lightness = p[2] / 100;
  final chroma = (1 - (2 * lightness - 1).abs()) * p[1] / 100;
  return _fromHue(p[0], chroma, lightness - chroma / 2);
}

List<double> _toHsl(Rgb c) {
  final (:hue, :high, :low) = _hueOf(c);
  final lightness = (high + low) / 2;
  final saturation = high == low
      ? 0.0
      : (high - low) / (1 - (2 * lightness - 1).abs());
  return [hue, saturation * 100, lightness * 100];
}

/// Der Farbton ist derselbe wie bei HSV und HSL, der Rückweg darum linear
/// (https://en.wikipedia.org/wiki/HSL_and_HSV#HSI_to_RGB). Mit den Winkeln der
/// anderen Bauart von HSI käme nicht wieder dieselbe Farbe heraus.
Rgb _fromHsi(List<double> p) {
  final saturation = p[1] / 100, intensity = p[2] / 100;
  final middle = 1 - (p[0] / 60 % 2 - 1).abs();
  final chroma = 3 * intensity * saturation / (1 + middle);
  return _fromHue(p[0], chroma, intensity * (1 - saturation));
}

List<double> _toHsi(Rgb c) {
  final (:hue, high: _, :low) = _hueOf(c);
  final intensity = (c.red + c.green + c.blue) / 3;
  final saturation = intensity == 0 ? 0.0 : max(0.0, 1 - low / intensity);
  return [hue, saturation * 100, intensity * 100];
}

Rgb _fromCmyk(List<double> p) {
  final light = 1 - p[3] / 100;
  return _clamped(
    (1 - p[0] / 100) * light,
    (1 - p[1] / 100) * light,
    (1 - p[2] / 100) * light,
  );
}

List<double> _toCmyk(Rgb c) {
  final high = max(max(c.red, c.green), c.blue);
  return [
    for (final part in [c.red, c.green, c.blue])
      high == 0 ? 0 : (high - part) / high * 100,
    (1 - high) * 100,
  ];
}

Rgb _fromCmy(List<double> p) =>
    _clamped(1 - p[0] / 100, 1 - p[1] / 100, 1 - p[2] / 100);
List<double> _toCmy(Rgb c) => [
  (1 - c.red) * 100,
  (1 - c.green) * 100,
  (1 - c.blue) * 100,
];

// Gewichte nach ITU-R BT.601.
const _weightRed = 0.299;
const _weightBlue = 0.114;
const _weightGreen = 1 - _weightRed - _weightBlue;
const _uMax = 43.6;
const _vMax = 61.5;

/// Aus Helligkeit und den Abständen von Blau und Rot, je -1 bis 1.
Rgb _fromLuma(double y, double blue, double red) {
  final r = y + red * (1 - _weightRed);
  final b = y + blue * (1 - _weightBlue);
  return _clamped(r, (y - _weightRed * r - _weightBlue * b) / _weightGreen, b);
}

({double y, double blue, double red}) _luma(Rgb c) {
  final y = _weightRed * c.red + _weightGreen * c.green + _weightBlue * c.blue;
  return (
    y: y,
    blue: (c.blue - y) / (1 - _weightBlue),
    red: (c.red - y) / (1 - _weightRed),
  );
}

Rgb _fromYuv(List<double> p) =>
    _fromLuma(p[0] / 100, p[1] / _uMax, p[2] / _vMax);
List<double> _toYuv(Rgb c) {
  final (:y, :blue, :red) = _luma(c);
  return [y * 100, blue * _uMax, red * _vMax];
}

Rgb _fromYPbPr(List<double> p) => _fromLuma(p[0] / 100, p[1] / 50, p[2] / 50);
List<double> _toYPbPr(Rgb c) {
  final (:y, :blue, :red) = _luma(c);
  return [y * 100, blue * 50, red * 50];
}

Rgb _fromYCbCr(List<double> p) =>
    _fromLuma((p[0] - 16) / 219, (p[1] - 128) / 112, (p[2] - 128) / 112);
List<double> _toYCbCr(Rgb c) {
  final (:y, :blue, :red) = _luma(c);
  return [16 + 219 * y, 128 + 112 * blue, 128 + 112 * red];
}

/// YIQ ist YUV, um 33° gedreht.
final _cos33 = cos(33 * pi / 180), _sin33 = sin(33 * pi / 180);

Rgb _fromYiq(List<double> p) => _fromYuv([
  p[0],
  -p[1] * _sin33 + p[2] * _cos33,
  p[1] * _cos33 + p[2] * _sin33,
]);
List<double> _toYiq(Rgb c) {
  final [y, u, v] = _toYuv(c);
  return [y, -u * _sin33 + v * _cos33, u * _cos33 + v * _sin33];
}

final _hex = RegExp(r'^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{3})$');

/// `#FF8000`, `FF8000`, `#F80` oder `F80`.
RgbColor? readHexColor(String text) {
  final digits = _hex.firstMatch(text.trim())?[1];
  if (digits == null) return null;
  final long = digits.length == 6
      ? digits
      : digits.split('').map((digit) => digit * 2).join();
  final value = int.parse(long, radix: 16);
  return RgbColor(value ~/ 0x10000, value ~/ 0x100 % 0x100, value % 0x100);
}

/// Zahlen eines Farbraums, getrennt durch Komma, Semikolon oder Leerzeichen.
///
/// `null`, wenn es nicht [count] Zahlen sind. `12,5; 30; 40` geht auch: Trennt
/// schon etwas anderes die Zahlen, ist das Komma ein Dezimalkomma.
List<double>? readColorNumbers(String text, int count) {
  for (final (separator, comma) in [
    (RegExp(r',?[\s;]+'), true),
    (RegExp(r'[\s;,]+'), false),
  ]) {
    final parts = text.trim().split(separator).where((part) => part.isNotEmpty);
    final numbers = [
      for (final part in parts)
        double.tryParse(comma ? part.replaceFirst(',', '.') : part),
    ];
    if (numbers.length == count && !numbers.contains(null)) {
      return numbers.nonNulls.toList();
    }
  }
  return null;
}

/// Liest die Farbe [text] im Farbraum [space] (`hex` oder eine ID aus
/// [colorSpaces]). Mit `#` am Anfang ist es immer ein Hexadezimalwert.
Result<Rgb> readColor(String space, String text, {String field = 'value'}) {
  Err<Rgb> error(String code) =>
      Err(AppException(code, fields: {'field': field}));
  if (space == 'hex' || text.trimLeft().startsWith('#')) {
    final color = readHexColor(text);
    return color == null ? error('error_color_hex') : Ok(color.exact);
  }
  final info = colorSpaceById(space);
  final parts = readColorNumbers(text, info.ranges.length);
  if (parts == null) return error('error_color_numbers');
  for (final (i, (low, high)) in info.ranges.indexed) {
    // Ein wenig Spielraum, weil Ergebnisse gerundet sind.
    if (!(parts[i] >= low - 0.001 && parts[i] <= high + 0.001)) {
      return error('error_color_range');
    }
  }
  return Ok(info.toRgb(parts));
}
