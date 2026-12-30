/// Ziffern als Weg aus Strichen, wie mit den Steuertasten eines Spiels
/// gezeichnet, und beliebige Wege als Bild.
library;

import '../optical_telegraphs/scene_parts.dart';
import '../../src/painter_scene.dart';

/// Vier oder acht Tasten: oben, links, unten, rechts, dann schräg nach links
/// oben, rechts oben, links unten und rechts unten.
const wasdKeySets = {
  'cursors': '↑←↓→↖↗↙↘',
  'nwse': 'NWSE',
  'nwso': 'NWSO',
  'arrows': '^<v>',
  'wasd': 'WASDQEYX',
  'uldr': 'ULDR',
  'olur': 'OLUR',
  'esdf': 'ESDFWRXC',
  'wqse': 'WQSE',
  'ijmk': 'IJMK',
  'vlzr': 'VLZR',
  'numeric': '84267913',
};

/// Je Ziffer die üblichen Wege.
const wasdPaths = <List<String>>[
  [
    '←↓↓→↑↑',
    '↓↓→↑↑←',
    '↓→↑↑←↓',
    '→↑↑←↓↓',
    '↑↑←↓↓→',
    '↑←↓↓→↑',
    '↑↑→↓↓←',
    '↑→↓↓←↑',
    '→↓↓←↑↑',
    '↓↓←↑↑→',
    '↓←↑↑→↓',
    '←↑↑→↓↓',
  ],
  ['↑↑', '↓↓'],
  ['→↓←↓→', '←↑→↑←'],
  ['→↓←→↓←', '→↑←→↑←'],
  ['↓→↑↓↓', '↓→↓↑↑', '↑↑↓←↑', '↓↓↑←↑'],
  ['→↑←↑→', '←↓→↓←'],
  ['←↓↓→↑←', '↓↓→↑←', '→↓←↑↑→', '→↓←↑↑', '←↓→↓←↑', '↓→↑←↑→', '↓→↑←↑', '↓→↓←↑'],
  ['↑↑←', '→↓↓'],
  [
    '↓→↓←↑→↑←',
    '→↓←↓→↑←↑',
    '↑→↓←↓→↑',
    '↓←↑→↑←↓',
    '↑←↓→↓←↑',
    '↓→↑←↑→↓',
    '←↓→↓←↑→↑',
    '↓←↓→↑←↑→',
    '↑→↑←↓→↓←',
    '→↑←↑→↓←↓',
    '←↑→↑←↓→↓',
    '↑←↑→↓←↓→',
    '↑↑→↓←→↓←',
    '→↑←→↑←↓↓',
    '↑↑←↓→←↓→',
    '←↑→←↑→↓↓',
    '↓↓→↑←→↑←',
    '→↓←→↓←↑↑',
    '↓↓←↑→←↑→',
    '←↓→←↓→↑↑',
    '→↓←↑↓↓→↑',
  ],
  [
    '←↓→↓↑↑',
    '←↑→↓↓',
    '↑←↓→↓',
    '←↑→↓↓←',
    '↑←↓→↓←',
    '←↓→↓←→↑↑',
    '↑↑←↓→',
    '↑←↑→↓',
    '→↑↑←↓→',
    '→↑←↑→↓',
    '↓↓←→↑←↑→',
    '←↓→↑↓↓',
    '←↓→↑↓↓←',
  ],
];

/// Reihenfolge der Tasten; die vier schrägen dürfen fehlen.
const _arrows = '↑←↓→↖↗↙↘';

const _steps = {
  '↑': (0, -1), '←': (-1, 0), '↓': (0, 1), '→': (1, 0), //
  '↖': (-1, -1), '↗': (1, -1), '↙': (-1, 1), '↘': (1, 1),
};

/// Pfeile → Tasten.
String wasdKeys(String path, List<String> keys) =>
    path.split('').map((arrow) => keys[_arrows.indexOf(arrow)]).join();

/// Tasten → Wege aus Pfeilen, einer je Zeichen. Leerraum trennt die Zeichen,
/// ebenso `.`, `/` und `|`, wenn sie keine Taste sind. Alles andere fällt weg.
List<String> wasdWords(String input, List<String> keys) {
  final arrows = {
    for (final (i, key) in keys.indexed) key.toUpperCase(): _arrows[i],
  };
  final words = [StringBuffer()];
  for (final rune in input.toUpperCase().runes) {
    final char = String.fromCharCode(rune);
    if (arrows[char] case final arrow?) {
      words.last.write(arrow);
    } else if (_separator.hasMatch(char)) {
      words.add(StringBuffer());
    }
  }
  return [
    for (final word in words)
      if (word.isNotEmpty) '$word',
  ];
}

final _separator = RegExp(r'[\s./|]');

/// Die Ziffer zu einem Weg: erst nach der Liste, sonst nach der Form. So wird
/// auch ein Weg erkannt, der dieselben Striche in anderer Folge zeichnet.
int? wasdDigit(String path) => _byPath[path] ?? _byShape[_shape(path)];

final _byPath = {
  for (final (digit, paths) in wasdPaths.indexed)
    for (final path in paths) path: digit,
};

final _byShape = {
  for (final (digit, paths) in wasdPaths.indexed)
    for (final path in paths) _shape(path): digit,
};

/// Ecken des Wegs; der Anfang liegt bei (0, 0).
List<(int, int)> _corners(String path) {
  final corners = [(0, 0)];
  for (final arrow in path.split('')) {
    final (x, y) = corners.last;
    final (dx, dy) = _steps[arrow]!;
    corners.add((x + dx, y + dy));
  }
  return corners;
}

/// Alle Striche ohne Richtung, Reihenfolge und Ort.
String _shape(String path) {
  final corners = _corners(path);
  final left = _min(corners.map((c) => c.$1)),
      top = _min(corners.map((c) => c.$2));
  return ({
    for (var i = 1; i < corners.length; i++)
      ([
        for (final (x, y) in [corners[i - 1], corners[i]])
          '${x - left},${y - top}',
      ]..sort()).join('-'),
  }.toList()..sort()).join(' ');
}

int _min(Iterable<int> values) => values.reduce((a, b) => a < b ? a : b);
int _max(Iterable<int> values) => values.reduce((a, b) => a > b ? a : b);

/// Das Bild eines Wegs.
PainterScene wasdScene(String path) {
  const line = 0.18, margin = 0.3;
  final corners = _corners(path);
  final left = _min(corners.map((c) => c.$1)),
      top = _min(corners.map((c) => c.$2)),
      width = _max(corners.map((c) => c.$1)) - left,
      height = _max(corners.map((c) => c.$2)) - top;
  final points = [
    for (final (x, y) in corners) (x - left + margin, y - top + margin),
  ];
  final seen = <String>{};
  return PainterScene(width + 2 * margin, height + 2 * margin, [
    for (final (x, y) in points)
      if (seen.add('$x,$y')) PainterCircle(x, y, line / 2),
    for (var i = 1; i < points.length; i++)
      if (seen.add('${points[i - 1]}${points[i]}') &&
          !seen.contains('${points[i]}${points[i - 1]}'))
        PainterPolygon(strokeOutline(points[i - 1], points[i], line)),
  ]);
}
