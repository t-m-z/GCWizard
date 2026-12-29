/// Zeichnung und Eingabe der Punkte.
library;

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';

const _sixDots = <String, (double, double)>{
  '1': (15, 15),
  '2': (15, 45),
  '3': (15, 75),
  '4': (45, 15),
  '5': (45, 45),
  '6': (45, 75),
};

const _eightDots = <String, (double, double)>{
  ..._sixDots,
  '7': (15, 105),
  '8': (45, 105),
};

const _nineDots = <String, (double, double)>{
  ..._sixDots,
  '7': (75, 15),
  '8': (75, 45),
  '9': (75, 75),
};

final _six = _input(_sixDots, width: 60, height: 90, example: '145');
final _eight = _input(_eightDots, width: 60, height: 120, example: '1457');
final _nine = _input(_nineDots, width: 90, height: 90, example: '23569');

/// Zeichnung ohne Nummern; rechts bleibt Abstand zum nächsten Zeichen.
PainterScene Function(Set<String> lit) brailleScene(Object? language) =>
    switch (language) {
      'euro' => (lit) => _scene(_eightDots, lit, 85, 120),
      'fakoo' => (lit) => _scene(_nineDots, lit, 120, 90),
      _ => (lit) => _scene(_sixDots, lit, 85, 90),
    };

PainterScene _scene(
  Map<String, (double, double)> dots,
  Set<String> lit,
  double width,
  double height, {
  bool numbers = false,
}) => PainterScene(width, height, [
  for (final MapEntry(key: name, value: (x, y)) in dots.entries) ...[
    PainterCircle(x, y, 11, id: name, tone: toneOf(lit.contains(name))),
    if (numbers) PainterText(x, y, name, size: 11, color: 0xFFFFFFFF),
  ],
]);

/// Sechs Punkte, beim Computerbraille acht, bei Fakoo neun.
DisplayInput brailleInput(Object? language) => switch (language) {
  'euro' => _eight,
  'fakoo' => _nine,
  _ => _six,
};

DisplayInput _input(
  Map<String, (double, double)> dots, {
  required double width,
  required double height,
  required String example,
}) => DisplayInput(
  segments: dots.keys.toList(),
  scene: (lit) => _scene(dots, lit, width, height, numbers: true),
  notation: (
    read: (token) => _read(token, dots.keys),
    write: (lit) => lit.isEmpty ? null : dots.keys.where(lit.contains).join(),
    example: example,
  ),
  side: 220,
);

/// Punktnummern in beliebiger Reihenfolge, auch als `1-4-5` oder `1,4,5`; eine
/// `0` steht für die leere Zelle.
Set<String>? _read(String token, Iterable<String> dots) {
  final numbers = token.replaceAll(RegExp('[-,.]'), '');
  if (numbers == '0') return const {};
  final lit = numbers.split('').toSet();
  return numbers.isNotEmpty && dots.toSet().containsAll(lit) ? lit : null;
}
