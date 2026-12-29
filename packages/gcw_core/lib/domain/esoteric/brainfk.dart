/// Brainf**k ausführen und erzeugen. Grundlage auch für Ook und Hohoho.
///
/// Der Generator folgt BrainJuck, Copyright (c) 2016 Anar Software LLC
/// (GNU GPL 3).
library;

import 'dart:math';

import 'program.dart';

const _cells = 32768;

/// Führt [code] aus; andere Zeichen als die acht Befehle zählen nicht. Fehlt
/// eine Eingabe, endet das Programm.
Future<void> interpretBrainfk(ProgramRun run, String code, String input) async {
  code = code.replaceAll(RegExp(r'[^><+\-.,\[\]]'), '');
  final partner = List.filled(code.length, -1);
  final open = <int>[];
  for (var i = 0; i < code.length; i++) {
    if (code[i] == '[') {
      open.add(i);
    } else if (code[i] == ']' && open.isNotEmpty) {
      final start = open.removeLast();
      partner[start] = i;
      partner[i] = start;
    }
  }

  final cells = List.filled(_cells, 0);
  var cell = 0;
  var read = 0;
  for (var i = 0; i < code.length; i++) {
    if (run.step()) await run.pause();
    switch (code[i]) {
      case '>':
        cell = (cell + 1) % _cells;
      case '<':
        cell = (cell - 1) % _cells;
      case '+':
        cells[cell] = (cells[cell] + 1) % 256;
      case '-':
        cells[cell] = (cells[cell] - 1) % 256;
      case '.':
        run.writeCode(cells[cell]);
      case ',':
        if (read >= input.length) return;
        cells[cell] = input.codeUnitAt(read++);
      case '[' when cells[cell] == 0:
        if (partner[i] < 0) throw ProgramStopped.loopClose;
        i = partner[i];
      case ']':
        if (partner[i] < 0) throw ProgramStopped.loopOpen;
        if (cells[cell] != 0) i = partner[i];
    }
  }
}

/// Programm, das [text] ausgibt; nur Zeichen bis 255.
String generateBrainfk(String text) {
  final code = StringBuffer();
  var previous = 0;
  for (final character in text.codeUnits) {
    final change = character - previous;
    final sign = change < 0 ? '-' : '+';
    final distance = change.abs();
    if (distance < 8) {
      code.write(sign * distance);
    } else {
      final loops = sqrt(distance).floor();
      code
        ..write('>${'+' * loops}[<${sign * (distance ~/ loops)}>-]<')
        ..write(sign * (distance % loops));
    }
    code.write('.');
    previous = character;
  }
  return code.toString();
}
