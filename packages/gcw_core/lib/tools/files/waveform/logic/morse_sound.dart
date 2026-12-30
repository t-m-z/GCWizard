/// Morsezeichen in einem Ton finden.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../../src/run_contract.dart';
import 'wav.dart';

/// So oft je Sekunde wird die Lautstärke gemessen, …
const _rate = 500;

/// … und zwar über so viele Messpunkte. Das glättet auch tiefe Töne.
const _window = 5;

/// Lautstärke über die Zeit, [_rate] Werte je Sekunde, alle Kanäle zusammen.
Future<Float64List> loudness(Wav wav, RunContext ctx) async {
  final count = max(1, (wav.seconds * _rate).ceil());
  final sums = Float64List(count);
  final sizes = Int32List(count);
  // Ein gleichbleibender Versatz ist kein Ton.
  final offsets = Float64List(wav.channels);
  const probes = 20000;
  final step = max(1, wav.frames ~/ probes);
  var probed = 0;
  for (var frame = 0; frame < wav.frames; frame += step) {
    for (var channel = 0; channel < wav.channels; channel++) {
      offsets[channel] += wav.sample(frame, channel);
    }
    probed++;
  }
  for (var channel = 0; channel < wav.channels; channel++) {
    offsets[channel] /= probed;
  }
  for (var frame = 0; frame < wav.frames; frame++) {
    final at = min(count - 1, frame * _rate ~/ wav.sampleRate);
    for (var channel = 0; channel < wav.channels; channel++) {
      final value = wav.sample(frame, channel) - offsets[channel];
      sums[at] += value * value;
    }
    sizes[at] += wav.channels;
    if (frame & 0x3FFF == 0) {
      ctx.progress(frame, wav.frames);
      await ctx.checkpoint();
    }
  }
  final result = Float64List(count);
  for (var i = 0; i < count; i++) {
    var sum = 0.0;
    var size = 0;
    for (
      var j = max(0, i - _window ~/ 2);
      j <= min(count - 1, i + _window ~/ 2);
      j++
    ) {
      sum += sums[j];
      size += sizes[j];
    }
    result[i] = size == 0 ? 0 : sqrt(sum / size);
  }
  return result;
}

typedef _Run = ({bool on, int length});

/// Der Morsecode in [loudness], Wörter durch `|` getrennt, und die Länge eines
/// Punktes in Millisekunden. `null`, wenn nichts an- und ausgeht.
///
/// [threshold] ist die Schwelle in Prozent zwischen leise und laut, [dot] die
/// Länge eines Punktes in Millisekunden oder 0.
({String code, int dot})? findMorse(
  Float64List loudness, {
  required int threshold,
  required int dot,
}) {
  final top = loudness.reduce(max);
  // Leiser als 0,1 % ist Stille.
  if (top < 0.001) return null;
  final sorted = [...loudness]..sort();
  // Einzelne Knackser sollen die Schwelle nicht verschieben.
  final half = sorted[(sorted.length * 0.99).floor()] / 2;
  final split = sorted.indexWhere((value) => value > half);
  if (split <= 0) return null;
  final quiet = sorted[split ~/ 2];
  final loud = sorted[(split + sorted.length) ~/ 2];
  final level = quiet + (loud - quiet) * threshold / 100;

  var runs = <_Run>[];
  for (final value in loudness) {
    final on = value > level;
    if (runs.isEmpty || runs.last.on != on) {
      runs.add((on: on, length: 1));
    } else {
      runs.last = (on: on, length: runs.last.length + 1);
    }
  }
  // Kürzer als 10 ms ist eine Störung, auch bei schnellem Morsen.
  runs = _joinShort(runs, 5);
  // Stille davor und danach gehört nicht dazu.
  if (runs.isNotEmpty && !runs.first.on) runs.removeAt(0);
  if (runs.isNotEmpty && !runs.last.on) runs.removeLast();
  if (runs.isEmpty) return null;

  final unit = dot > 0 ? dot * _rate / 1000 : _unit(runs);
  if (dot > 0) runs = _joinShort(runs, (unit / 3).ceil());
  final wordGap = _wordGap([
    for (final run in runs)
      if (!run.on && run.length >= 2 * unit) run.length,
  ], unit);
  final code = StringBuffer();
  for (final (:on, :length) in runs) {
    if (on) {
      code.write(length < 2 * unit ? '.' : '-');
    } else if (length >= wordGap) {
      code.write(' | ');
    } else if (length >= 2 * unit) {
      code.write(' ');
    }
  }
  return (code: '$code', dot: (unit * 1000 / _rate).round());
}

/// Schlägt Abschnitte unter [shortest] den Nachbarn zu.
List<_Run> _joinShort(List<_Run> runs, int shortest) {
  final result = <_Run>[];
  for (final run in runs) {
    final short = run.length < shortest && result.isNotEmpty;
    if (result.isNotEmpty && (short || result.last.on == run.on)) {
      result.last = (
        on: result.last.on,
        length: result.last.length + run.length,
      );
    } else {
      result.add(run);
    }
  }
  return result;
}

/// Länge eines Punktes: Die kürzesten Töne und Pausen dauern je einen Punkt.
double _unit(List<_Run> runs) {
  final lengths = [for (final run in runs) run.length]..sort();
  final shortest = lengths[lengths.length ~/ 20];
  double? middle({required bool on}) {
    final units = [
      for (final run in runs)
        if (run.on == on && run.length < 2 * shortest) run.length,
    ]..sort();
    return units.isEmpty ? null : units[units.length ~/ 2].toDouble();
  }

  // Durch das Glätten werden Töne etwas länger und Pausen um so viel kürzer.
  final on = middle(on: true), off = middle(on: false);
  return on == null || off == null ? on ?? off! : (on + off) / 2;
}

/// Ab dieser Länge trennt eine Pause Wörter. Richtig sind drei Punkte zwischen
/// Zeichen und sieben zwischen Wörtern; oft sind beide Pausen aber gedehnt.
/// Dann zählt der erste deutliche Sprung zwischen den vorkommenden Längen.
double _wordGap(List<int> gaps, double unit) {
  gaps.sort();
  for (var i = 1; i < gaps.length; i++) {
    if (gaps[i] > 1.5 * gaps[i - 1]) return sqrt(gaps[i] * gaps[i - 1]);
  }
  return 5 * unit;
}
