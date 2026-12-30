/// Noten auf zwei Systemen mit Violin- und Bassschlüssel.
library;

import 'dart:math';

import '../../../../domain/optical_telegraphs/scene_parts.dart';
import '../../../../src/painter_scene.dart';
import '../../_common/note_outlines.dart';

/// Stufe über dem C der tiefsten Oktave und ob ein Kreuz davor steht. Das
/// mittlere C (MIDI 60) hat Stufe 35.
({int step, bool sharp}) staffPosition(int note) {
  const steps = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];
  return (
    step: note ~/ 12 * 7 + steps[note % 12],
    sharp: const {1, 3, 6, 8, 10}.contains(note % 12),
  );
}

const _middleC = 35;

/// Linien von unten nach oben: G bis a für den Bass, e′ bis f″ für den Diskant.
const _bass = [25, 27, 29, 31, 33], _treble = [37, 39, 41, 43, 45];

/// Abstand zweier Stufen.
const _half = 15.0;
const _noteWidth = 90.0, _clefWidth = 100.0;
const _paper = 0xFFFFFFFF, _ink = 0xFF101820;

/// So viele Noten stehen in einer Zeile.
const notesPerLine = 8;

/// Eine Zeichnung je Zeile, alle mit demselben Ausschnitt.
List<PainterScene> staffLines(List<int> notes) {
  final positions = notes.map(staffPosition).toList();
  final high = max(48, positions.map((p) => p.step).reduce(max) + 2);
  final low = min(22, positions.map((p) => p.step).reduce(min) - 2);
  double y(int step) => (high - step) * _half;
  final columns = min(notesPerLine, notes.length);
  final width = _clefWidth + columns * _noteWidth, height = y(low);
  PainterShape line(int step, double from, double to) =>
      PainterPolygon(rectOutline(from, y(step) - 1, to - from, 2), color: _ink);
  PainterShape outline(Outline points, double x, double y, double scale) =>
      PainterPolygon([
        for (final (px, py) in points) (x + px * scale, y + py * scale),
      ], color: _ink);
  return [
    for (var start = 0; start < notes.length; start += notesPerLine)
      PainterScene(width, height, [
        PainterPolygon(rectOutline(0, 0, width, height), color: _paper),
        for (final step in [..._bass, ..._treble]) line(step, 0, width),
        outline(trebleClef, 8, y(_treble[2]), 1),
        outline(bassClef, 8, y(_bass[2]), 1),
        PainterCircle(86.2, y(_bass[2]) - 18.5, 8.2, color: _ink),
        PainterCircle(86.2, y(_bass[2]) - 44.2, 8.2, color: _ink),
        for (final (i, (:step, :sharp))
            in positions.skip(start).take(notesPerLine).indexed)
          if (_clefWidth + i * _noteWidth case final left) ...[
            if (step == _middleC) line(step, left + 30, left + 86),
            for (var s = _treble.last + 2; s <= step; s += 2)
              line(s, left + 30, left + 86),
            for (var s = _bass.first - 2; s >= step; s -= 2)
              line(s, left + 30, left + 86),
            PainterPolygon([
              for (var a = 0; a < 24; a++)
                (
                  left + 58 + 21 * cos(pi * a / 12),
                  y(step) + 14 * sin(pi * a / 12),
                ),
            ], color: _ink),
            if (sharp) outline(sharpSign, left + 17, y(step), 0.8),
          ],
      ]),
  ];
}
