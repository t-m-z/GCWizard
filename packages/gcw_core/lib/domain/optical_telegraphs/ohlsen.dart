/// Klappentelegraf von Ole Ohlsen (Norwegen, 1808): sechs Klappen, die nach
/// oben (`o`) oder unten (`u`) zeigen oder waagerecht stehen.
///
/// Der Code ist die Summe der Werte aller Klappen. Manche Zahlen kommen dabei
/// nicht vor, etwa 230; vergeben sind nur Codes bis 081.
library;

import '../../src/display_input.dart';
import '../../src/painter_scene.dart';
import 'ohlsen_book.dart';
import 'scene_parts.dart';
import 'telegraph_book.dart';

final ohlsenCodes = TelegraphBook(ohlsenBook);

const _shutters = {'a1', 'b1', 'c1', 'a2', 'b2', 'c2'};
const _values = {
  ...{'a1o': 100, 'b1o': 1, 'c1o': 2, 'a1u': 3, 'b1u': 4, 'c1u': 5},
  ...{'a2o': 10, 'b2o': 20, 'c2o': 30, 'a2u': 40, 'b2u': 50, 'c2u': 60},
};

/// Je Code eine Stellung. Manche Summen ergeben sich auf mehrere Arten; es
/// gelten die Stellungen der alten App, sonst die mit den wenigsten Klappen.
final Map<int, Set<String>> _displays = () {
  final displays = <int, Set<String>>{};
  void add(Set<String> display) {
    final sum = _sum(display);
    final known = displays[sum];
    if (known == null || known.length > display.length) displays[sum] = display;
  }

  Iterable<Set<String>> row(String row) sync* {
    for (final a in ['o', '', 'u']) {
      for (final b in ['', 'o', 'u']) {
        for (final c in ['', 'u', 'o']) {
          yield {
            if (a.isNotEmpty) 'a$row$a',
            if (b.isNotEmpty) 'b$row$b',
            if (c.isNotEmpty) 'c$row$c',
          };
        }
      }
    }
  }

  // 70 ist in der alten App 40 + 30, nicht 60 + 10.
  bool preferred(Set<String> ten) =>
      ten.containsAll({'c2o', 'a2u'}) || ten.containsAll({'c2o', 'b2u'});
  final tens = [
    ...row('2').where(preferred),
    ...row('2').where((ten) => !preferred(ten)),
  ];
  for (final units in row('1')) {
    for (final ten in tens) {
      add({...units, ...ten});
    }
  }
  return displays;
}();

int _sum(Iterable<String> lit) =>
    lit.fold(0, (sum, name) => sum + (_values[name] ?? 0));

Set<String>? _read(String token) =>
    RegExp(r'^\d{1,3}$').hasMatch(token) ? _displays[int.parse(token)] : null;

/// Der Code eines Zeichens, immer drei Ziffern.
String ohlsenCode(Set<String> lit) => '${_sum(lit)}'.padLeft(3, '0');

PainterScene _scene(Set<String> lit) => PainterScene(120, 120, [
  for (final shutter in _shutters)
    if ((
          5.0 + 40 * (shutter.codeUnitAt(0) - 0x61),
          shutter.endsWith('1') ? 5.0 : 65.0,
        )
        case (final x, final y)) ...[
      PainterPolygon(rectOutline(x - 1.5, y - 1.5, 33, 53), color: frameColor),
      for (final (position, dy) in const [('o', 0.0), ('u', 30.0)])
        PainterPolygon(
          rectOutline(x, y + dy, 30, 20),
          id: '$shutter$position',
          tone: toneOf(lit.contains('$shutter$position')),
        ),
      // Die waagerechte Klappe, von der Kante gesehen.
      PainterPolygon(
        rectOutline(x, y + 22, 30, 6),
        tone: toneOf(
          !lit.contains('${shutter}o') && !lit.contains('${shutter}u'),
        ),
      ),
    ],
]);

/// Eine Klappe hat nur eine Stellung.
Set<String> _tap(Set<String> lit, String name) {
  if (lit.contains(name)) return lit.difference({name});
  final shutter = name.substring(0, 2);
  return {
    name,
    for (final other in lit)
      if (!other.startsWith(shutter)) other,
  };
}

final ohlsenInput = DisplayInput(
  segments: _values.keys.toList(),
  scene: _scene,
  tap: _tap,
  notation: (read: _read, write: ohlsenCode, example: '060'),
);
