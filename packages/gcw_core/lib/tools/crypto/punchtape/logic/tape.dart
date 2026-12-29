/// Ein Lochstreifen: Reihen aus Löchern, ihre Codes und ihr Bild.
///
/// Die Plätze einer Reihe heißen `h1`, `h2` … von links nach rechts. Wie die
/// Binärzahl beginnt eine Reihe links mit dem höchsten Bit, also mit Loch 5
/// (54321). Nur beim Code von Baudot (1926) stehen dort die Löcher 54 123.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../domain/teletypewriter/codes.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';

const _baudot1926 = 'baudot';

/// Codes, zu denen die alte App keine Führungslöcher zeigt.
const _withoutFeed = {'baudot_1888', 'murray', 'siemens', 'western_union'};

int _bits(String code) => teletypewriterCodes[code]!.bits;

/// Nummern der Löcher von links nach rechts.
List<int> _holes(String code) => code == _baudot1926
    ? const [5, 4, 1, 2, 3]
    : [for (var hole = _bits(code); hole > 0; hole--) hole];

int _number(String place) => int.parse(place.substring(1));

Set<String> tapeRow(int value, String code) {
  final bits = _bits(code);
  return {
    for (var place = 1; place <= bits; place++)
      if (value >> (bits - place) & 1 == 1) 'h$place',
  };
}

int tapeValue(Set<String> row, String code) {
  final bits = _bits(code);
  return row.fold(0, (sum, place) => sum | 1 << (bits - _number(place)));
}

/// Dieselbe Reihe von der Rückseite gesehen.
Set<String> mirrorRow(Set<String> row, String code) => {
  for (final place in row) 'h${_bits(code) + 1 - _number(place)}',
};

/// Liest eine Reihe, deren Löcher von links nach rechts in der Reihenfolge
/// [holes] stehen.
int readRow(Set<String> row, String code, List<int> holes) {
  final punched = {for (final place in row) holes[_number(place) - 1]};
  return tapeValue({
    for (final (i, hole) in _holes(code).indexed)
      if (punched.contains(hole)) 'h${i + 1}',
  }, code);
}

/// Andere Reihenfolgen der Löcher, in denen man einen Streifen lesen kann.
List<(String labelKey, List<int> holes)> otherOrders(String code) {
  final rising = [for (var hole = 1; hole <= _bits(code); hole++) hole];
  return [
    ('punchtape.rising', rising),
    if (code == _baudot1926) ('punchtape.falling', rising.reversed.toList()),
  ];
}

/// Eingabe durch Antippen; geschrieben wird binär oder dezimal.
DisplayInput tapeInput(String code, {required bool decimal}) {
  final bits = _bits(code);
  final binary = RegExp('^[01]{$bits}\$');
  return DisplayInput(
    segments: [for (var place = 1; place <= bits; place++) 'h$place'],
    scene: (lit) => tapeScene(lit, code),
    notation: (
      read: (token) {
        final value = decimal
            ? int.tryParse(token)
            : binary.hasMatch(token)
            ? int.parse(token, radix: 2)
            : null;
        return value == null || value < 0 || value >= 1 << bits
            ? null
            : tapeRow(value, code);
      },
      write: (lit) => writeRow(tapeValue(lit, code), code, decimal: decimal),
      example: writeRow(13, code, decimal: decimal),
    ),
  );
}

String writeRow(int value, String code, {required bool decimal}) =>
    decimal ? '$value' : value.toRadixString(2).padLeft(_bits(code), '0');

/// Eine Reihe auf einem Stück Streifen mit dem kleinen Führungsloch.
PainterScene tapeScene(Set<String> lit, String code, {bool mirrored = false}) {
  final bits = _bits(code);
  final feed = _withoutFeed.contains(code) ? 0 : 1;
  // Fünf Löcher: 543°21, bei Baudot 54°123. Ab sechs Löchern liegt das
  // Führungsloch zwischen 3 und 4 (ECMA-10).
  final left = code == _baudot1926
      ? 2
      : bits == 5
      ? 3
      : bits - 3;
  final before = mirrored ? bits - left : left;
  final width = bits + feed * 0.7;
  double x(int place) => place - 0.3 + (place > before ? feed * 0.7 : 0);
  return PainterScene(width + 0.4, 1, [
    for (final edge in [0.0, width + 0.34])
      PainterPolygon(rectOutline(edge, 0, 0.06, 1), color: mastColor),
    if (feed == 1) PainterCircle(before + 0.55, 0.5, 0.16, color: mastColor),
    for (var place = 1; place <= bits; place++)
      PainterCircle(
        x(place),
        0.5,
        0.38,
        id: 'h$place',
        tone: toneOf(lit.contains('h$place')),
      ),
  ]);
}

/// Der ganze Streifen, von oben nach unten; ein langer läuft in bis zu drei
/// Bahnen weiter.
PainterScene tapeStrip(
  List<Set<String>> rows,
  String code, {
  bool mirrored = false,
}) => tiledScene(
  [for (final row in rows) tapeScene(row, code, mirrored: mirrored)],
  columns: 3,
  gap: 1,
  down: max(8, (rows.length / 3).ceil()),
);
