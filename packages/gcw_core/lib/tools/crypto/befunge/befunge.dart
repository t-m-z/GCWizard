/// Befunge-93: ein Programm auf einer Fläche von 80 mal 25 Zeichen, die an den
/// Rändern zusammenhängt. https://en.wikipedia.org/wiki/Befunge
library;

import '../../../domain/esoteric/program.dart';
import '../../../domain/randomizer/seeded_random.dart';
import 'characters.dart';

const _width = 80;
const _height = 25;

typedef BefungeStep = ({int x, int y, String command, String stack});

/// Zeilen und Spalten des Programms, mit Leerzeichen aufgefüllt; `null`, wenn
/// es nicht auf die Fläche passt.
List<List<BigInt>>? readBefunge(String program) {
  final lines = program.trimRight().split(RegExp(r'\r?\n'));
  if (lines.length > _height || lines.any((line) => line.length > _width)) {
    return null;
  }
  return [
    for (var y = 0; y < _height; y++)
      [
        for (final unit
            in (y < lines.length ? lines[y] : '').padRight(_width).codeUnits)
          BigInt.from(unit),
      ],
  ];
}

/// Die ersten Schritte landen in [trace]. [random] ist für `?`.
Future<void> interpretBefunge(
  ProgramRun run,
  List<List<BigInt>> field,
  String input,
  SeededRandom random, {
  List<BefungeStep>? trace,
}) async {
  final stack = <BigInt>[];
  var x = 0;
  var y = 0;
  var direction = (1, 0);
  var text = false;
  var read = 0;

  BigInt pop() => stack.isEmpty ? BigInt.zero : stack.removeLast();
  void move() {
    x = (x + direction.$1) % _width;
    y = (y + direction.$2) % _height;
  }

  void calculate(BigInt Function(BigInt a, BigInt b) rule) {
    final b = pop();
    final a = pop();
    stack.add(rule(a, b));
    if (stack.last.bitLength > 100000) throw ProgramStopped.memory;
  }

  BigInt divisor(BigInt value) =>
      value == BigInt.zero ? throw ProgramStopped.division : value;

  (int, int) place() {
    final row = pop();
    final column = pop();
    if (row.isNegative ||
        row >= BigInt.from(_height) ||
        column.isNegative ||
        column >= BigInt.from(_width)) {
      throw ProgramStopped.position;
    }
    return (row.toInt(), column.toInt());
  }

  while (true) {
    if (run.step()) await run.pause();
    final value = field[y][x];
    final command = value >= BigInt.from(32) && value <= BigInt.from(0xFFFF)
        ? String.fromCharCode(value.toInt())
        : '';
    if (trace != null && trace.length < programTraceLimit) {
      trace.add((
        x: x,
        y: y,
        command: command.isEmpty ? '$value' : command,
        stack: stack.join(' '),
      ));
    }
    if (text && command != '"' && command != '”') {
      stack.add(value);
      move();
      continue;
    }
    switch (command) {
      case ' ':
        break;
      case '@':
        return;
      case '>':
        direction = (1, 0);
      case '<':
        direction = (-1, 0);
      case '^':
        direction = (0, -1);
      case 'v':
        direction = (0, 1);
      case '?':
        direction = const [(1, 0), (-1, 0), (0, -1), (0, 1)][random.nextInt(4)];
      case '_':
        direction = pop() == BigInt.zero ? (1, 0) : (-1, 0);
      case '|':
        direction = pop() == BigInt.zero ? (0, 1) : (0, -1);
      case '#':
        move();
      case '"' || '”':
        text = !text;
      case '+':
        calculate((a, b) => a + b);
      case '-':
        calculate((a, b) => a - b);
      case '*':
        calculate((a, b) => a * b);
      case '/':
        calculate((a, b) => a ~/ divisor(b));
      case '%':
        calculate((a, b) => a.remainder(divisor(b)));
      case '`' || "'":
        calculate((a, b) => a > b ? BigInt.one : BigInt.zero);
      case '!':
        stack.add(pop() == BigInt.zero ? BigInt.one : BigInt.zero);
      case ':':
        stack.addAll(List.filled(2, pop()));
      case r'\':
        final top = pop();
        final below = pop();
        stack.addAll([top, below]);
      case r'$':
        pop();
      case '.':
        run.write('${pop()} ');
      case ',':
        final code = pop();
        run.writeCode(code.isValidInt ? code.toInt() : -1);
      case '&':
        final word = RegExp(r'\s*(\S+)\s?').matchAsPrefix(input, read);
        if (word == null) throw ProgramStopped.noInput;
        final number = BigInt.tryParse(word[1]!);
        if (number == null) throw ProgramStopped.invalidInput;
        read = word.end;
        stack.add(number);
      case '~':
        if (read >= input.length) throw ProgramStopped.noInput;
        stack.add(BigInt.from(input.codeUnitAt(read++)));
      case 'g':
        final (row, column) = place();
        stack.add(field[row][column]);
      case 'p':
        final (row, column) = place();
        field[row][column] = pop();
      default:
        if (command.isNotEmpty && '0123456789'.contains(command)) {
          stack.add(BigInt.parse(command));
        } else {
          throw ProgramStopped.command;
        }
    }
    move();
  }
}

/// So lang darf ein Text für den Generator höchstens sein.
const befungeTextLimit = 160;

/// Programm, das [text] ausgibt; nur Zeichen bis 255.
String generateBefunge(String text) {
  // Die Zeichen kommen von hinten auf den Stapel. Der Weg läuft abwechselnd
  // nach rechts und nach links; am Rand geht es eine Zeile tiefer.
  const room = _width - 2;
  var code = [
    for (final unit in text.codeUnits.reversed) befungeCharacters[unit],
  ].join();
  // Der letzte Pfeil nach unten darf nicht auf den Rand fallen.
  if (code.length % room == room - 1) code += ' ';
  code += 'v';

  final lines = <String>[];
  for (var start = 0; start < code.length; start += room) {
    final last = start + room >= code.length;
    final part = code.substring(start, last ? null : start + room);
    final row = '>$part${last ? '' : 'v'}';
    if (start ~/ room % 2 == 0) {
      lines.add(row.padRight(_width));
    } else {
      final mirrored = row.replaceFirst('>', '<').split('').reversed.join();
      lines.add(mirrored.padLeft(_width));
    }
  }
  final count = '${text.length}'.padLeft(3, '0');
  return [
    ...lines,
    '${'v'.padRight(lines.last.indexOf('v'))}>',
    '>52*52**${count[0]}*52*${count[1]}*${count[2]}++1+>1-:v',
    r'                    ^,\ _@',
  ].join('\n');
}
