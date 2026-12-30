/// Morsecode aus Blinken lesen: ähnliche Bilder zusammenfassen, helle finden,
/// Zeiten in Punkte, Striche und Pausen übersetzen.
library;

import 'dart:math';

import '../../../../domain/animations/animation.dart';
import '../../../../domain/images/image_file.dart';

/// Signal oder Pause mit dieser Dauer.
typedef Signal = ({bool on, int duration});

/// Fasst Bilder zusammen, deren Farbwerte sich um höchstens 2 unterscheiden.
/// Ergebnis: Nummer der Gruppe je Bild.
List<int> similarImages(List<Samples> images) {
  final first = <Samples>[];
  final groups = <int>[];
  for (final image in images) {
    var group = first.indexWhere((other) => _similar(image, other));
    if (group < 0) {
      group = first.length;
      first.add(image);
    }
    groups.add(group);
  }
  return groups;
}

bool _similar(Samples a, Samples b) {
  if (a.width != b.width || a.height != b.height) return false;
  for (var i = 0; i < a.data.length; i++) {
    if ((a.data[i] - b.data[i]).abs() > 2) return false;
  }
  return true;
}

/// Ab diesem Unterschied der drei Farbwerte zusammen (von 765) zählt ein Punkt
/// zum Licht.
const _lightDifference = 230;

/// Nummern der hellen Bilder. Verglichen werden nur Punkte, die sich deutlich
/// ändern, sonst alle. [counts] sagt, wie oft jedes Bild vorkommt: Seltene, zum
/// Beispiel ein Schlussbild, sind kein Signal.
Set<int> brightImages(List<Samples> all, List<int> counts) {
  final often = counts.reduce(max);
  final usual = [
    for (final (i, count) in counts.indexed)
      if (count * 10 >= often) i,
  ];
  if (usual.length < 2) return const {};
  final images = [for (final i in usual) all[i]];
  final points = images.map((i) => i.width * i.height).reduce(min);
  List<double> brightness({required bool changing}) {
    final sums = List.filled(images.length, 0.0);
    for (var p = 0; p < points * 3; p += 3) {
      if (changing) {
        var low = 765, high = 0;
        for (final image in images) {
          final sum = image.data[p] + image.data[p + 1] + image.data[p + 2];
          low = min(low, sum);
          high = max(high, sum);
        }
        if (high - low < _lightDifference) continue;
      }
      for (final (i, image) in images.indexed) {
        sums[i] +=
            0.299 * image.data[p] +
            0.587 * image.data[p + 1] +
            0.114 * image.data[p + 2];
      }
    }
    return sums;
  }

  var sums = brightness(changing: true);
  if (sums.every((s) => s == 0)) sums = brightness(changing: false);
  final middle = (sums.reduce(min) + sums.reduce(max)) / 2;
  return {
    for (final (i, sum) in sums.indexed)
      if (sum > middle) usual[i],
  };
}

/// Folge aus Signalen und Pausen, gleiche hintereinander zusammengefasst.
List<Signal> signalsOf(List<Shown> frames, bool Function(int image) isOn) {
  final result = <Signal>[];
  for (final (:image, :duration) in frames) {
    final on = isOn(image);
    if (result.isNotEmpty && result.last.on == on) {
      result.last = (on: on, duration: result.last.duration + duration);
    } else {
      result.add((on: on, duration: duration));
    }
  }
  return result;
}

/// Längen, über denen ein Signal ein Strich, eine Pause das Ende eines Zeichens
/// und das Ende eines Wortes ist.
typedef Levels = ({int dash, int letter, int word});

/// Länger als jede Dauer. Verschieben um 40 Bit ginge im Browser nicht.
const _never = 0x10000000000;

Levels levelsOf(List<Signal> signals) {
  final on = _durations(signals, on: true),
      off = _durations(signals, on: false);
  final shortest = [...on.take(1), ...off.take(1)].fold(_never, min);
  final dashes = _jumps(on), gaps = _jumps(off);
  // Ob Zeichen von Anfang an lang sind (nur Striche, keine kurzen Pausen), zeigt
  // erst der Vergleich mit der kürzesten Länge überhaupt.
  bool isLong(List<int> sorted) =>
      sorted.isNotEmpty && sorted.first >= shortest * 2;
  final last = off.lastOrNull ?? _never;
  // Eine Pause ab fünf Punkten trennt Wörter, eine kürzere Zeichen.
  int word(int level) => last >= shortest * 5 ? level : last;
  final (letterLevel, wordLevel) = switch ((isLong(off), gaps)) {
    (true, []) => (off.first - 1, word(off.first - 1)),
    (true, [final first, ...]) => (off.first - 1, first),
    (false, []) => (last, last),
    (false, [final only]) => (only, word(only)),
    (false, [final first, final second, ...]) => (first, second),
  };
  return (
    dash:
        dashes.firstOrNull ??
        (isLong(on) ? on.first - 1 : on.lastOrNull ?? _never),
    letter: letterLevel,
    word: wordLevel,
  );
}

List<int> _durations(List<Signal> signals, {required bool on}) => [
  for (final signal in signals)
    if (signal.on == on) signal.duration,
]..sort();

/// Mitten zwischen zwei Längen, die sich um mehr als ein Fünftel unterscheiden.
List<int> _jumps(List<int> sorted) => [
  for (var i = 1; i < sorted.length; i++)
    if (sorted[i] > sorted[i - 1] * 1.2) (sorted[i - 1] + sorted[i]) ~/ 2,
];

/// Morsecode mit `|` zwischen Wörtern.
String morseOf(List<Signal> signals) {
  final levels = levelsOf(signals);
  final result = StringBuffer();
  for (final (:on, :duration) in signals) {
    result.write(
      on
          ? (duration > levels.dash ? '-' : '.')
          : duration > levels.word
          ? ' | '
          : duration > levels.letter
          ? ' '
          : '',
    );
  }
  return '$result'
      .trim()
      .replaceFirst(RegExp(r'^\| *'), '')
      .replaceFirst(RegExp(r' *\|$'), '');
}
