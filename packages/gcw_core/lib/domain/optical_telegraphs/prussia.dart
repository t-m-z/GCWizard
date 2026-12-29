/// Preußischer optischer Telegraf: drei Ebenen, von unten `a`, `b`, `c`, mit je
/// zwei Flügeln.
///
/// Rechts stehen die Stellungen 1 bis 3, links 4 bis 6. Beide Flügel einer
/// Ebene schreiben sich als `4.1` bis `5.3`; mit 6 links werden daraus 7 bis 9.
/// <https://de.wikipedia.org/wiki/Preußischer_optischer_Telegraf>
library;

import '../../src/display_input.dart';
import '../../src/painter_scene.dart';
import 'prussia_book.dart';
import 'scene_parts.dart';
import 'telegraph_book.dart';

final _book = TelegraphBook(prussiaBook);

const _levels = ['a', 'b', 'c'];

/// Die Ziffern der drei Ebenen; `null`, wenn [token] kein Code ist. Zwischen
/// den Ebenen dürfen `A`, `B` und `C` stehen: `A5.3B7C4.3`.
List<String>? _split(String token) {
  final match = RegExp(
    r'^a?([45]\.[1-3]|\d)b?([45]\.[1-3]|\d)c?([45]\.[1-3]|\d)$',
    caseSensitive: false,
  ).firstMatch(token);
  return match == null ? null : [match[1]!, match[2]!, match[3]!];
}

Set<String>? _read(String token) {
  final levels = _split(token);
  if (levels == null) return null;
  return {
    for (final (i, digits) in levels.indexed)
      for (final position in switch (digits) {
        '0' => const <String>[],
        '7' => const ['1', '6'],
        '8' => const ['2', '6'],
        '9' => const ['3', '6'],
        _ => digits.split('.'),
      })
        '${_levels[i]}$position',
  };
}

String? _write(Set<String> lit) {
  final code = StringBuffer();
  for (final level in _levels) {
    final positions = [
      for (final name in lit)
        if (name.startsWith(level)) int.parse(name.substring(1)),
    ]..sort();
    switch (positions) {
      case []:
        code.write(0);
      case [final one]:
        code.write(one);
      case [final right && <= 3, 6]:
        code.write(6 + right);
      case [final right && <= 3, final left && >= 4]:
        code.write('$left.$right');
      default:
        return null;
    }
  }
  return '$code';
}

/// Bedeutung eines Codes. Stationsnummern stehen auf den unteren Ebenen:
/// `124.3` ist `004.3` für Station 12.
String prussiaText(String code) {
  final text = _book.textOf(code);
  if (_book.textsOf(code).isNotEmpty) {
    return text.replaceAll('##', code.startsWith('00') ? '00' : '++');
  }
  if (_split(code) case [final tens, final ones, final kind]
      when tens.length == 1 && ones.length == 1 && kind.length == 3) {
    return _book.textOf('00$kind').replaceAll('##', '$tens$ones');
  }
  return text;
}

List<String> encodePrussia(String text) => _book.encode(text);

/// Umrisse der Flügel einer Ebene und die Flächen zum Antippen, bezogen auf
/// die oberste Ebene.
const _arms = <String, ({Outline arm, Outline zone})>{
  '1': (
    arm: [(60, 50), (60, 40), (80, 20), (90, 30)],
    zone: [(60, 15), (110, 15), (110, 45), (60, 45)],
  ),
  '2': (
    arm: [(60, 50), (100, 50), (100, 60), (60, 60)],
    zone: [(60, 45), (110, 45), (110, 65), (60, 65)],
  ),
  '3': (
    arm: [(60, 60), (90, 80), (80, 90), (60, 70)],
    zone: [(60, 65), (110, 65), (110, 95), (60, 95)],
  ),
  '4': (
    arm: [(50, 60), (50, 70), (30, 90), (20, 80)],
    zone: [(0, 65), (50, 65), (50, 95), (0, 95)],
  ),
  '5': (
    arm: [(10, 50), (50, 50), (50, 60), (10, 60)],
    zone: [(0, 45), (50, 45), (50, 65), (0, 65)],
  ),
  '6': (
    arm: [(50, 50), (20, 30), (30, 20), (50, 40)],
    zone: [(0, 15), (50, 15), (50, 45), (0, 45)],
  ),
};

const _offsets = {'a': 160.0, 'b': 80.0, 'c': 0.0};

Outline _down(Outline outline, double dy) => [
  for (final (x, y) in outline) (x, y + dy),
];

PainterScene _scene(Set<String> lit, {required bool all}) => PainterScene(
  110,
  290,
  [
    PainterPolygon(rectOutline(50, 10, 10, 270), color: mastColor),
    for (final MapEntry(key: level, value: dy) in _offsets.entries)
      for (final MapEntry(key: position, value: (:arm, :zone)) in _arms.entries)
        if (all || lit.contains('$level$position')) ...[
          PainterPolygon(
            _down(arm, dy),
            tone: toneOf(lit.contains('$level$position')),
          ),
          if (all)
            PainterPolygon(
              _down(zone, dy),
              id: '$level$position',
              tone: toneOf(lit.contains('$level$position')),
              color: invisible,
            ),
        ],
  ],
);

PainterScene prussiaScene(Set<String> lit) => _scene(lit, all: false);

/// Jeder Flügel hat nur eine Stellung.
Set<String> _tap(Set<String> lit, String name) {
  if (lit.contains(name)) return lit.difference({name});
  bool sameArm(String other) =>
      other[0] == name[0] &&
      (int.parse(other[1]) <= 3) == (int.parse(name[1]) <= 3);
  return {
    name,
    for (final other in lit)
      if (!sameArm(other)) other,
  };
}

final prussiaInput = DisplayInput(
  segments: [
    for (final level in _levels)
      for (var position = 1; position <= 6; position++) '$level$position',
  ],
  scene: (lit) => _scene(lit, all: true),
  tap: _tap,
  notation: (read: _read, write: _write, example: '5.374.3'),
  side: 340,
);
