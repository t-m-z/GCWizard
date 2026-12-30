/// Notenlinien: Eingabe durch Antippen und Zeichnung des Ergebnisses.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/display_input.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/note_outlines.dart';
import 'notes.dart';

const _sharp = 'k';
const _flat = 'b';

/// Notenpositionen von oben nach unten, `n1` ist die tiefste.
final _positions = [for (var n = notePositions; n > 0; n--) 'n$n'];

/// Abstand zweier Positionen; die Linien liegen doppelt so weit auseinander.
const _half = 15.0;
const _margin = 25.0;
const _height = 2 * _margin + (notePositions - 1) * _half;

/// Höhe der Position `n`.
double _y(int n) => _margin + (notePositions - n) * _half;

// Die fünf Linien liegen auf den Positionen 10 bis 18.
const _lowestLine = 10;
const _highestLine = 18;

final _inputs = {for (final clef in Clef.values) clef: _input(clef)};

DisplayInput staffInput(Clef clef) => _inputs[clef]!;

DisplayInput _input(Clef clef) => DisplayInput(
  segments: [..._positions, _sharp, _flat],
  scene: (lit) => _inputScene(clef, lit),
  tap: _tap,
  notation: (
    read: (token) {
      final note = readNote(token, german: false);
      return note == null ? null : segmentsOfNote(clef, note);
    },
    write: (lit) => switch (noteOfSegments(clef, lit)) {
      final note? => scientificName(note),
      null => null,
    },
    example: 'F#4',
  ),
  side: 340,
);

Set<String> _tap(Set<String> lit, String segment) {
  if (lit.contains(segment)) return lit.difference({segment});
  const signs = {_sharp, _flat};
  return {
    ...signs.contains(segment)
        ? lit.difference(signs)
        : lit.intersection(signs),
    segment,
  };
}

/// `null`, wenn die Note nicht auf die Linien dieses Schlüssels passt.
Set<String>? segmentsOfNote(Clef clef, Note note) {
  final n = note.step - clef.lowest + 1;
  if (n < 1 || n > notePositions) return null;
  return {
    'n$n',
    ...switch (note.accidental) {
      null => const {},
      Accidental.sharp => const {_sharp},
      Accidental.flat => const {_flat},
    },
  };
}

/// `null`, wenn es nicht genau eine Note mit höchstens einem Vorzeichen ist.
Note? noteOfSegments(Clef clef, Set<String> lit) {
  final n = _position(lit);
  if (n == null || lit.containsAll(const {_sharp, _flat})) return null;
  return (
    step: clef.lowest + n - 1,
    accidental: lit.contains(_sharp)
        ? Accidental.sharp
        : lit.contains(_flat)
        ? Accidental.flat
        : null,
  );
}

int? _position(Set<String> lit) {
  final notes = [
    for (final name in lit)
      if (name.startsWith('n')) int.parse(name.substring(1)),
  ];
  return notes.length == 1 ? notes.single : null;
}

PainterScene _inputScene(Clef clef, Set<String> lit) {
  const width = 400.0;
  return PainterScene(width, _height, [
    for (var n = 2; n <= notePositions; n += 2)
      n >= _lowestLine && n <= _highestLine
          ? _line(n, 0, width)
          : _line(n, 160, width),
    ..._clefShapes(clef, 5),
    ..._accidental(sharpSign, 125, _y(17), _sharp, lit, tap: true),
    ..._accidental(flatSign, 125, _y(11), _flat, lit, tap: true),
    // Versetzt, damit jede Note groß genug zum Antippen ist.
    for (final (i, name) in _positions.indexed) ...[
      PainterPolygon(
        _head(370 - i % 4 * 60, _y(notePositions - i)),
        tone: toneOf(lit.contains(name)),
      ),
      PainterPolygon(
        rectOutline(340 - i % 4 * 60, _y(notePositions - i) - 15, 60, 30),
        id: name,
        color: invisible,
      ),
    ],
  ]);
}

/// Schlüssel und Noten; alle Bilder zeigen denselben Ausschnitt.
List<PainterScene> staffScenes(Clef clef, List<Set<String>> displays) {
  var low = _lowestLine - 5, high = _highestLine + 4;
  for (final n in displays.map(_position).nonNulls) {
    low = min(low, n - 2);
    high = max(high, n + 3);
  }
  final top = _y(high), height = _y(low) - top;
  PainterScene scene(double width, List<PainterShape> shapes) =>
      PainterScene(width, height, [
        for (var n = _lowestLine; n <= _highestLine; n += 2)
          _line(n, 0, width, top),
        ...shapes,
      ]);
  return [
    scene(100, _clefShapes(clef, 8, top)),
    for (final display in displays) scene(100, _noteShapes(display, top)),
  ];
}

List<PainterShape> _noteShapes(Set<String> lit, double top) {
  final n = _position(lit);
  final y = _y(n ?? (_lowestLine + _highestLine) ~/ 2) - top;
  return [
    if (n != null) ...[
      for (var line = _highestLine + 2; line <= n; line += 2)
        _line(line, 34, 96, top),
      for (var line = _lowestLine - 2; line >= n; line -= 2)
        _line(line, 34, 96, top),
      PainterPolygon(_head(65, y)),
    ],
    if (lit.contains(_sharp)) ..._accidental(sharpSign, 20, y, _sharp, lit),
    if (lit.contains(_flat)) ..._accidental(flatSign, 20, y, _flat, lit),
  ];
}

PainterShape _line(int n, double from, double to, [double top = 0]) =>
    PainterPolygon(
      rectOutline(from, _y(n) - top - 1, to - from, 2),
      color: mastColor,
    );

Outline _head(double x, double y) => [
  for (var i = 0; i < 24; i++)
    (x + 21 * cos(pi * i / 12), y + 14 * sin(pi * i / 12)),
];

List<PainterShape> _accidental(
  Outline sign,
  double x,
  double y,
  String name,
  Set<String> lit, {
  bool tap = false,
}) => [
  PainterPolygon(_moved(sign, x, y, 0.8), tone: toneOf(lit.contains(name))),
  if (tap)
    PainterPolygon(
      rectOutline(x - 25, y - 45, 50, 80),
      id: name,
      color: invisible,
    ),
];

Outline _moved(Outline outline, double x, double y, [double scale = 1]) => [
  for (final (px, py) in outline) (x + px * scale, y + py * scale),
];

List<PainterShape> _clefShapes(Clef clef, double x, [double top = 0]) {
  final y = _y((_lowestLine + _highestLine) ~/ 2) - top;
  PainterShape part(Outline outline) =>
      PainterPolygon(_moved(outline, x, y), color: mastColor);
  return switch (clef) {
    Clef.treble => [part(trebleClef)],
    Clef.bass => [
      part(bassClef),
      PainterCircle(x + 78.2, y - 18.5, 8.2, color: mastColor),
      PainterCircle(x + 78.2, y - 44.2, 8.2, color: mastColor),
    ],
    Clef.alto => [
      part(rectOutline(0, -60, 15, 120)),
      part(rectOutline(20, -60, 5, 120)),
      part(altoClef),
    ],
  };
}
