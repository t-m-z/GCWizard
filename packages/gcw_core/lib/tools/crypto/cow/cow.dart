/// COW ausführen und erzeugen: https://bigzaphod.github.io/COW/
///
/// Interpreter nach C-COW-Interpreter, Copyright (c) 2020 Marco Fras (MIT).
/// Generator nach https://frank-buss.de/cow.html, mit Erlaubnis.
library;

import '../../../domain/esoteric/program.dart';

const _commands = [
  'moo',
  'mOo',
  'moO',
  'mOO',
  'Moo',
  'MOo',
  'MoO',
  'MOO',
  'OOO',
  'MMM',
  'OOM',
  'oom', //
];
const _loopEnd = 0;
const _loopStart = 7;
const _maxCells = 1000000;

/// Die Befehle im Text; alles andere zählt nicht.
List<int> _parse(String code) {
  code = code.replaceAll(RegExp(r'\s'), '');
  final program = <int>[];
  var i = 0;
  while (i + 3 <= code.length) {
    final command = _commands.indexOf(code.substring(i, i + 3));
    if (command >= 0) program.add(command);
    i += command >= 0 ? 3 : 1;
  }
  return program;
}

Future<void> interpretCow(ProgramRun run, String code, String input) async {
  final program = _parse(code);
  final cells = [0];
  var cell = 0;
  int? register;
  var read = 0;
  var position = 0;

  // Führt einen Befehl aus und nennt die Stelle des nächsten.
  int execute(int command) {
    switch (command) {
      case _loopEnd:
        // Der Befehl direkt davor zählt bei der Suche nicht mit.
        var depth = 0;
        for (var i = position - 2; i >= 0; i--) {
          if (program[i] == _loopEnd) depth++;
          if (program[i] == _loopStart && depth-- == 0) return i;
        }
        throw ProgramStopped.loopOpen;
      case 1:
        if (cell == 0) throw ProgramStopped.memory;
        cell--;
      case 2:
        if (++cell == cells.length) cells.add(0);
        if (cell == _maxCells) throw ProgramStopped.memory;
      case 3:
        final value = cells[cell];
        // Sich selbst aufzurufen ist verboten.
        if (value == 3 || value < 0 || value >= _commands.length) {
          throw ProgramStopped.command;
        }
        return execute(value);
      case 4:
        if (cells[cell] == 0) {
          if (read >= input.length) throw ProgramStopped.noInput;
          cells[cell] = input.codeUnitAt(read++);
        } else {
          run.writeCode(cells[cell] % 256);
        }
      case 5:
        cells[cell]--;
      case 6:
        cells[cell]++;
      case _loopStart when cells[cell] == 0:
        // Der Befehl direkt danach zählt bei der Suche nicht mit.
        var depth = 0;
        for (var i = position + 2; i < program.length; i++) {
          if (program[i] == _loopStart) depth++;
          if (program[i] == _loopEnd && depth-- == 0) return i + 1;
        }
        throw ProgramStopped.loopClose;
      case 8:
        cells[cell] = 0;
      case 9:
        if (register case final value?) {
          cells[cell] = value;
          register = null;
        } else {
          register = cells[cell];
        }
      case 10:
        run.write('${cells[cell]}\n');
      case 11:
        final number = RegExp(r'\s*([+-]?[0-9]{1,15})')
            .matchAsPrefix(input, read);
        if (number == null) {
          throw input.substring(read).trim().isEmpty
              ? ProgramStopped.noInput
              : ProgramStopped.invalidInput;
        }
        cells[cell] = int.parse(number[1]!);
        read = number.end;
    }
    return position + 1;
  }

  while (position < program.length) {
    if (run.step()) await run.pause();
    position = execute(program[position]);
  }
}

/// Programm, das [text] ausgibt; nur Zeichen von 1 bis 127.
String generateCow(String text) {
  // Zuerst 8, 16, 32 und 64 in die Zellen 1 bis 4; danach ist Zelle 5 dran.
  const double = ' MMM moO MMM MMM moO MMM MOO MOo mOo MoO moO moo mOo';
  final code = StringBuffer('OOO${' MoO' * 8}')
    ..write(double * 2)
    ..write(' MMM moO MMM MMM moO MMM MOO MOo mOo MoO moO moo');
  for (var character in text.codeUnits) {
    code.write(' OOO moO OOO mOo');
    for (final (bit, back) in const [(64, 1), (32, 2), (16, 3)]) {
      if (character <= bit) continue;
      code
        ..write(' mOo' * back)
        ..write(' MMM')
        ..write(' moO' * back)
        ..write(' MMM MOO MOo moO MoO mOo moo');
      character -= bit;
    }
    code
      ..write(' moO')
      ..write(' MoO' * character)
      ..write(' Moo mOo');
  }
  return code.toString();
}
