/// Beatnik: Der Scrabble-Wert jedes Wortes ist ein Befehl.
/// https://cliffle.com/esoterica/beatnik/
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../domain/scrabble/scrabble.dart';
import '../../../domain/scrabble/sets.dart';

/// Ein Wort mit seinem Wert.
typedef BeatnikWord = ({int value, String word});

typedef BeatnikStep = ({int position, int value, String stack});

/// Diese Befehle brauchen das nächste Wort als Zahl.
const _withNumber = {5, 13, 14, 15, 16};

const _names = {
  5: 'push', 6: 'pop', 7: 'add', 8: 'input', 9: 'output', 10: 'sub', //
  11: 'swap', 12: 'double', 13: 'jump 0 +', 14: 'jump !0 +',
  15: 'jump 0 -', 16: 'jump !0 -', 17: 'exit',
};

String beatnikName(int value) => _names[value] ?? '';

/// Der Befehl des Wortes an der Stelle [i], `null` für die Zahl eines Befehls.
List<String?> beatnikNames(List<int> values) {
  final names = <String?>[];
  for (var i = 0; i < values.length; i++) {
    names.add(beatnikName(values[i]));
    if (_withNumber.contains(values[i]) && ++i < values.length) names.add(null);
  }
  return names;
}

/// Worte und ihre Werte. Ein Programm nur aus Zahlen gilt als schon berechnet.
/// Wörter ohne Wert zählen nicht.
List<BeatnikWord> readBeatnik(String program, ScrabbleSet set) {
  final parts = program.trim().split(RegExp(r'\s+'));
  if (parts.every(RegExp(r'^[0-9]{1,9}$').hasMatch)) {
    return [for (final part in parts) (value: int.parse(part), word: '')];
  }
  return [
    for (final match in RegExp(
      r'[\p{L}\p{M}]+',
      unicode: true,
    ).allMatches(program))
      if (_wordValue(match[0]!, set) case final value when value > 0)
        (value: value, word: match[0]!),
  ];
}

int _wordValue(String word, ScrabbleSet set) =>
    scrabbleTiles(word, set).fold(0, (sum, part) => sum + (part.tile?.$1 ?? 0));

Future<void> interpretBeatnik(
  ProgramRun run,
  List<int> program,
  String input, {
  List<BeatnikStep>? trace,
}) async {
  final stack = <int>[];
  var read = 0;
  var i = 0;

  int pop() => stack.isEmpty ? throw ProgramStopped.stack : stack.removeLast();
  int number() =>
      i + 1 < program.length ? program[++i] : throw ProgramStopped.position;

  while (i < program.length) {
    if (run.step()) await run.pause();
    final command = program[i];
    if (trace != null && trace.length < programTraceLimit) {
      trace.add((position: i + 1, value: command, stack: stack.join(' ')));
    }
    switch (command) {
      case 5:
        stack.add(number());
      case 6:
        pop();
      case 7:
        stack.add(pop() + pop());
      case 8:
        if (read >= input.length) throw ProgramStopped.noInput;
        stack.add(input.codeUnitAt(read++));
      case 9:
        run.writeCode(pop());
      case 10:
        final top = pop();
        stack.add(pop() - top);
      case 11:
        final top = pop();
        final below = pop();
        stack.addAll([top, below]);
      case 12:
        final top = pop();
        stack.addAll([top, top]);
      case 13 || 14:
        final jump = (pop() == 0) == (command == 13);
        final count = number();
        if (jump) i += count;
      case 15 || 16:
        final start = i;
        final jump = (pop() == 0) == (command == 15);
        final count = number();
        // Gezählt ab dem Befehl selbst, wie in der alten App.
        if (jump) i = start - count;
        if (i < -1) throw ProgramStopped.position;
      case 17:
        return;
    }
    i++;
  }
}

/// Zahlenfolge, die [text] ausgibt. Zu jeder Zahl muss man selbst ein Wort mit
/// diesem Wert finden; darum werden große Zahlen zufällig in kleine zerlegt.
List<int> generateBeatnik(String text, SeededRandom random) {
  final program = <int>[];
  for (final unit in text.codeUnits.reversed) {
    var rest = unit;
    var parts = 0;
    while (rest > 23) {
      final part = random.nextInt(20) + 4;
      rest -= part;
      program.addAll([5, part, if (++parts > 1) 7]);
    }
    program.addAll([5, rest, if (parts > 0) 7]);
  }
  return [...program, ...List.filled(text.length, 9), 17];
}
