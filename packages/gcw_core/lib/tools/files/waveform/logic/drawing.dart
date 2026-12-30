/// Die Wellenform als Zeichnung.
library;

import 'dart:math';

import '../../../../src/painter_scene.dart';
import '../../../../src/run_contract.dart';
import 'wav.dart';

/// Punkte je Zeile, Höhe je Kanal und wie viel Zeit in eine Zeile passt.
const _width = 600, _height = 80.0, _secondsPerRow = 10, _maxRows = 12;

/// Mehr Kanäle werden nicht gezeichnet.
const _maxChannels = 8;

/// Eine Zeichnung je Zeile, darin die Kanäle untereinander. Lange Töne stehen
/// in mehreren Zeilen, sonst wären einzelne Zeichen nicht zu erkennen.
Future<List<PainterScene>> drawWaveform(Wav wav, RunContext ctx) async {
  final rows = (wav.seconds / _secondsPerRow).ceil().clamp(1, _maxRows);
  final channels = min(wav.channels, _maxChannels);
  final columns = rows * _width;
  final scenes = <PainterScene>[];
  for (var row = 0; row < rows; row++) {
    final shapes = <PainterShape>[];
    for (var channel = 0; channel < channels; channel++) {
      final middle = (channel + 0.5) * _height;
      final top = <(double, double)>[], bottom = <(double, double)>[];
      for (var x = 0; x < _width; x++) {
        final column = row * _width + x;
        final from = column * wav.frames ~/ columns;
        final to = max(from + 1, (column + 1) * wav.frames ~/ columns);
        var low = 1.0, high = -1.0;
        for (var frame = from; frame < min(to, wav.frames); frame++) {
          final value = wav.sample(frame, channel);
          if (value < low) low = value;
          if (value > high) high = value;
        }
        // Stille bleibt als dünne Linie sichtbar.
        top.add((x.toDouble(), middle - high * (_height / 2 - 1) - 0.5));
        bottom.add((x.toDouble(), middle - low * (_height / 2 - 1) + 0.5));
        await ctx.checkpoint();
      }
      shapes.add(PainterPolygon([...top, ...bottom.reversed]));
    }
    scenes.add(PainterScene(_width.toDouble(), channels * _height, shapes));
  }
  return scenes;
}
