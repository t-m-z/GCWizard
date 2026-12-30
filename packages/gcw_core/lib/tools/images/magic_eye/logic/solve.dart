/// Autostereogramme lösen, nach
/// https://github.com/piellardj/stereogram-solver.
library;

import 'dart:typed_data';

import '../../../../src/run_contract.dart';

const _minOffset = 10, _maxLines = 50;

/// So breit muss ein Bild sein, damit der Versatz zu finden ist.
const minSolveWidth = 33;

/// Der Abstand, in dem sich das Muster wiederholt. [data] sind Rot, Grün, Blau
/// je Punkt.
Future<int> findOffset(
  int width,
  int height,
  Uint8List data,
  RunContext ctx,
) async {
  final step = height < _maxLines ? 1.0 : height / _maxLines;
  final lines = [for (var y = 0.0; y < height; y += step) y.floor()];
  final differences = <double>[];
  for (var offset = _minOffset; offset <= width ~/ 3; offset++) {
    var total = 0;
    for (final y in lines) {
      final row = y * width * 3, end = row + width * 3;
      for (var i = row + offset * 3; i < end; i++) {
        total += (data[i] - data[i - offset * 3]).abs();
      }
    }
    differences.add(total / 3 / (lines.length * (width - offset)));
    if (offset % 16 == 0) await ctx.checkpoint();
  }
  return _end(differences) + _minOffset;
}

/// Beim richtigen Versatz ist der Unterschied klein und steigt gleich danach
/// stark an. Gesucht ist die Stelle vor dem stärksten Anstieg.
int _end(List<double> differences) {
  var best = 1, highest = -1.0;
  for (var i = 2; i < differences.length - 1; i++) {
    final rise = differences[i + 1] - differences[i];
    if (rise > highest) {
      best = i;
      highest = rise;
    }
  }
  for (var i = 0; i < 3; i++) {
    if (best > 0 && differences[best - 1] < differences[best]) best--;
  }
  return best;
}

/// Unterschied jedes Punkts zum Punkt [offset] weiter links. Der erste Streifen
/// bleibt, wie er ist.
Uint8List difference(int width, Uint8List data, int offset) {
  final result = Uint8List.fromList(data);
  final row = width * 3, shift = offset * 3;
  for (var start = 0; start < data.length; start += row) {
    for (var i = start + shift; i < start + row; i++) {
      result[i] = (data[i] - data[i - shift]).abs();
    }
  }
  return result;
}
