/// Klappentelegraf von Niclas Edelcrantz: neun Klappen in drei Spalten und
/// eine darüber.
///
/// Jede Spalte ist eine Ziffer von 0 bis 7, die Klappen zählen von oben 1, 2, 4.
/// Die Klappe `t0` darüber schreibt sich als `a` vor den drei Ziffern.
library;

import '../../src/display_input.dart';
import '../../src/painter_scene.dart';
import 'edelcrantz_books.dart';
import 'scene_parts.dart';
import 'telegraph_book.dart';

final edelcrantzBook1795 = TelegraphBook(edelcrantz1795);
final edelcrantzBook1808 = TelegraphBook(edelcrantz1808);
final edelcrantzBookMuseum = TelegraphBook(edelcrantzMuseum);

/// Nachts bedeuten Lichter das Gegenteil der Klappen: Jede Ziffer ergänzt sich
/// zu 7. Die oberste Klappe bleibt.
String edelcrantzNight(String code) =>
    code.replaceAllMapped(RegExp('[0-7]'), (m) => '${7 - int.parse(m[0]!)}');

const _columns = ['a', 'b', 'c'];
final _code = RegExp(r'^(a?)([0-7])([0-7])([0-7])$', caseSensitive: false);

Set<String>? _read(String token) {
  final match = _code.firstMatch(token);
  if (match == null) return null;
  return {
    if (match[1]!.isNotEmpty) 't0',
    for (final (i, column) in _columns.indexed)
      for (var row = 0; row < 3; row++)
        if (int.parse(match[i + 2]!) & (1 << row) != 0) '$column${row + 1}',
  };
}

String _write(Set<String> lit) {
  final digits = [
    for (final column in _columns)
      [
        for (var row = 0; row < 3; row++)
          if (lit.contains('$column${row + 1}')) 1 << row,
      ].fold(0, (a, b) => a + b),
  ];
  return '${lit.contains('t0') ? 'a' : ''}${digits.join()}';
}

final _shutters = {
  't0': (45.0, 5.0),
  for (final (i, column) in _columns.indexed)
    for (var row = 1; row <= 3; row++)
      '$column$row': (5.0 + 40 * i, 5.0 + 30 * row),
};

PainterScene edelcrantzScene(Set<String> lit) => PainterScene(120, 120, [
  for (final (x, y) in _shutters.values)
    PainterPolygon(rectOutline(x - 1.5, y - 1.5, 33, 23), color: frameColor),
  for (final MapEntry(key: name, value: (x, y)) in _shutters.entries)
    PainterPolygon(
      rectOutline(x, y, 30, 20),
      id: name,
      tone: toneOf(lit.contains(name)),
    ),
]);

final edelcrantzInput = DisplayInput(
  segments: _shutters.keys.toList(),
  scene: edelcrantzScene,
  notation: (read: _read, write: _write, example: '013'),
);
