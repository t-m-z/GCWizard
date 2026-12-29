/// Whitespace: Befehle nur aus Leerzeichen, Tabulator und Zeilenumbruch.
///
/// Befehle nach https://esolangs.org/wiki/Whitespace; Schreibweisen wie in der
/// alten App.
library;

import '../../../domain/esoteric/program.dart';

enum _Op {
  push('  ', number: true),
  duplicate(' \n '),
  copy(' \t ', number: true),
  swap(' \n\t'),
  discard(' \n\n'),
  slide(' \t\n', number: true),
  add('\t   '),
  subtract('\t  \t'),
  multiply('\t  \n'),
  divide('\t \t '),
  modulo('\t \t\t'),
  store('\t\t '),
  retrieve('\t\t\t'),
  mark('\n  ', label: true),
  call('\n \t', label: true),
  jump('\n \n', label: true),
  jumpZero('\n\t ', label: true),
  jumpNegative('\n\t\t', label: true),
  back('\n\t\n'),
  end('\n\n\n'),
  printCharacter('\t\n  '),
  printNumber('\t\n \t'),
  readCharacter('\t\n\t '),
  readNumber('\t\n\t\t');

  const _Op(this.code, {this.number = false, this.label = false});

  final String code;
  final bool number;
  final bool label;
}

/// `null` als Befehl: Ab hier ist das Programm nicht lesbar.
typedef _Instruction = ({_Op? op, BigInt? number, String label});

/// Sucht die passende Schreibweise: echte Leerzeichen, `[Space][Tab][LF]`, die
/// Buchstaben S, T, L oder deutsch L, T, U. Es gilt die mit den meisten
/// Zeichen. [letters] sind die Buchstaben für die lesbare Fassung.
({String code, String letters}) readWhitespace(String input) {
  String only(String text) => text.replaceAll(RegExp(r'[^ \t\n]'), '');
  String fromLetters(String letters) => [
    for (final sign in input.toLowerCase().split(''))
      if (letters.contains(sign)) ' \t\n'[letters.indexOf(sign)],
  ].join();

  var best = (code: only(input), letters: 'stl');
  for (final letters in const ['stl', 'ltu']) {
    final code = fromLetters(letters);
    if (code.length > best.code.length) best = (code: code, letters: letters);
  }
  final words = only(
    input
        .toLowerCase()
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('[space]', ' ')
        .replaceAll('[tab]', '\t')
        .replaceAll('[lf]', '\n'),
  );
  return words.length > best.code.length ? (code: words, letters: 'stl') : best;
}

/// Das Programm lesbar, mit einem Buchstaben je Zeichen.
String whitespaceLetters(String code, String letters) => code
    .replaceAll(' ', letters[0])
    .replaceAll('\t', letters[1])
    .replaceAll('\n', letters[2]);

List<_Instruction> _parse(String code) {
  final program = <_Instruction>[];
  const unreadable = (op: null, number: null, label: '');
  var i = 0;
  while (i < code.length) {
    final op = _Op.values
        .where((op) => code.startsWith(op.code, i))
        .firstOrNull;
    if (op == null) return program..add(unreadable);
    i += op.code.length;
    if (!op.number && !op.label) {
      program.add((op: op, number: null, label: ''));
      continue;
    }
    final end = code.indexOf('\n', i);
    if (end < 0) return program..add(unreadable);
    final parameter = code.substring(i, end);
    i = end + 1;
    program.add((
      op: op,
      number: op.number ? _number(parameter) : null,
      label: op.label ? parameter : '',
    ));
  }
  return program;
}

/// Erst das Vorzeichen, dann die Ziffern im Zweiersystem.
BigInt _number(String signs) {
  if (signs.length < 2) return BigInt.zero;
  final digits = signs.substring(1).replaceAll(' ', '0').replaceAll('\t', '1');
  final value = BigInt.parse(digits, radix: 2);
  return signs[0] == '\t' ? -value : value;
}

/// Zur kleineren Zahl gerundet, wie im ersten Interpreter (Haskell).
BigInt _divide(BigInt a, BigInt b) {
  if (b == BigInt.zero) throw ProgramStopped.division;
  final result = a ~/ b;
  return a.remainder(b) != BigInt.zero && a.isNegative != b.isNegative
      ? result - BigInt.one
      : result;
}

Future<void> interpretWhitespace(
  ProgramRun run,
  String code,
  String input,
) async {
  final program = _parse(code);
  final labels = {
    for (final (i, line) in program.indexed)
      if (line.op == _Op.mark) line.label: i,
  };
  final stack = <BigInt>[];
  final heap = <BigInt, BigInt>{};
  final calls = <int>[];
  var read = 0;
  var i = 0;

  BigInt pop() =>
      stack.isEmpty ? throw ProgramStopped.stack : stack.removeLast();
  int target(String label) => labels[label] ?? (throw ProgramStopped.position);
  void calculate(BigInt Function(BigInt a, BigInt b) rule) {
    final b = pop();
    stack.add(rule(pop(), b));
    // Sonst wächst die Zahl in einer Endlosschleife ohne Grenze.
    if (stack.last.bitLength > 100000) throw ProgramStopped.memory;
  }

  while (true) {
    if (i >= program.length) throw ProgramStopped.noEnd;
    if (run.step()) await run.pause();
    final (:op, :number, :label) = program[i++];
    switch (op) {
      case null:
        throw ProgramStopped.command;
      case _Op.push:
        stack.add(number!);
      case _Op.duplicate:
        stack.addAll(List.filled(2, pop()));
      case _Op.copy:
        if (number!.isNegative || number >= BigInt.from(stack.length)) {
          throw ProgramStopped.stack;
        }
        stack.add(stack[stack.length - 1 - number.toInt()]);
      case _Op.swap:
        final top = pop();
        final below = pop();
        stack.addAll([top, below]);
      case _Op.discard:
        pop();
      case _Op.slide:
        final top = pop();
        final all = number!.isNegative || number > BigInt.from(stack.length);
        stack
          ..length -= all ? stack.length : number.toInt()
          ..add(top);
      case _Op.add:
        calculate((a, b) => a + b);
      case _Op.subtract:
        calculate((a, b) => a - b);
      case _Op.multiply:
        calculate((a, b) => a * b);
      case _Op.divide:
        calculate(_divide);
      case _Op.modulo:
        calculate((a, b) => a - b * _divide(a, b));
      case _Op.store:
        final value = pop();
        heap[pop()] = value;
      case _Op.retrieve:
        stack.add(heap[pop()] ?? BigInt.zero);
      case _Op.mark:
        break;
      case _Op.call:
        calls.add(i);
        if (calls.length > 100000) throw ProgramStopped.memory;
        i = target(label);
      case _Op.jump:
        i = target(label);
      case _Op.jumpZero:
        if (pop() == BigInt.zero) i = target(label);
      case _Op.jumpNegative:
        if (pop().isNegative) i = target(label);
      case _Op.back:
        if (calls.isEmpty) throw ProgramStopped.position;
        i = calls.removeLast();
      case _Op.end:
        return;
      case _Op.printCharacter:
        final value = pop();
        run.writeCode(value.isValidInt ? value.toInt() : -1);
      case _Op.printNumber:
        run.write('${pop()}');
      case _Op.readCharacter:
        if (read >= input.length) throw ProgramStopped.noInput;
        heap[pop()] = BigInt.from(input.codeUnitAt(read++));
      case _Op.readNumber:
        // Eine Zahl bis zum nächsten Leerzeichen, das mitgelesen wird.
        final word = RegExp(r'\s*(\S+)\s?').matchAsPrefix(input, read);
        if (word == null) throw ProgramStopped.noInput;
        final value = BigInt.tryParse(word[1]!);
        if (value == null) throw ProgramStopped.invalidInput;
        read = word.end;
        heap[pop()] = value;
    }
  }
}

/// Programm, das [text] ausgibt: Zeichen in den Speicher, dann eine Schleife.
String generateWhitespace(String text) {
  String push(int value) {
    final digits = value == 0 ? '' : value.toRadixString(2);
    return '   ${digits.replaceAll('0', ' ').replaceAll('1', '\t')}\n';
  }

  final characters = [...text.runes, 0];
  return [
    for (final (i, character) in characters.indexed)
      '${push(i)}${push(character)}\t\t ',
    '    \n\n    \t\n \n \t\t\t \n \n\t  \t \n\t\n     \t\n\t   \n \n  \t\n\n   \t \n\n\n\n',
  ].join();
}
