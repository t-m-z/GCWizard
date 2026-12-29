/// Malbolge: http://www.lscheffer.com/malbolge_spec.html
///
/// Interpreter nach Ben Olmstead. Generator nach Matthias Ernst (2012, 2015),
/// http://www.matthias-ernst.eu/malbolge.html (CC0 1.0).
library;

import '../../../domain/esoteric/program.dart';

const _size = 59049;

/// Zeichen und Stelle ergeben den Befehl.
const _commands =
    '+b(29e*j1VMEKLyC})8&m#~W>qxdRp0wkrUo[D7,XTcA"lI.v%{gJh4G\\-=O@5`_3i<?Z\';FNQuY]szf\$!BS/|t:Pn6^Ha';

/// So wird ein Befehl verschlüsselt, nachdem er gelaufen ist.
const _encryption =
    '5z]&gqtyfr\$(we4{WP)H-Zn,[%\\3dL+Q;>U!pJS72FhOA1CB6v^=I_0/8|jsb9m<.TVac`uY*MK\'X~xDl}REokN:#?G"i@';

const _meanings = {
  'j': 'd = [d]',
  'i': 'c = [d]',
  '*': 'a = [d] = rot [d]',
  'p': 'a = [d] = crazy a, [d]',
  '<': 'out a',
  '/': 'in a',
  'v': 'end',
  'o': 'nop',
};

const _crazy = [
  [4, 3, 3, 1, 0, 0, 1, 0, 0],
  [4, 3, 5, 1, 0, 2, 1, 0, 2],
  [5, 5, 4, 2, 2, 1, 2, 2, 1],
  [4, 3, 3, 1, 0, 0, 7, 6, 6],
  [4, 3, 5, 1, 0, 2, 7, 6, 8],
  [5, 5, 4, 2, 2, 1, 8, 8, 7],
  [7, 6, 6, 7, 6, 6, 4, 3, 3],
  [7, 6, 8, 7, 6, 8, 4, 3, 5],
  [8, 8, 7, 8, 8, 7, 5, 5, 4],
];

int _operation(int x, int y) {
  var result = 0;
  for (var power = 1; power < _size; power *= 9) {
    result += _crazy[y ~/ power % 9][x ~/ power % 9] * power;
  }
  return result;
}

int _rotate(int value) => value ~/ 3 + value % 3 * 19683;

bool _printable(int value) => value > 32 && value < 127;

typedef MalbolgeStep = ({int position, String command, String meaning});

/// Programm nur aus Befehlsbuchstaben in das eigentliche Programm umrechnen;
/// anderes bleibt, wie es ist.
String _fromCommands(String program) =>
    program.split('').every(_meanings.containsKey)
    ? String.fromCharCodes([
        for (var i = 0; i < program.length; i++)
          (_commands.indexOf(program[i]) - i) % 94 + 33,
      ])
    : program;

/// Das Programm in Befehlsbuchstaben.
String malbolgeCommands(String program) => [
  for (var i = 0; i < program.length; i++)
    _commands[(program.codeUnitAt(i) - 33 + i) % 94],
].join();

/// Mit [strict] endet das Programm an Werten, die kein Befehl sind. Sonst
/// werden sie wie Befehle gelesen, aber nicht verschlüsselt. Die ersten
/// Schritte landen in [trace].
Future<void> interpretMalbolge(
  ProgramRun run,
  String program,
  String input, {
  required bool strict,
  List<MalbolgeStep>? trace,
}) async {
  program = _fromCommands(program.replaceAll(RegExp(r'\s'), ''));
  if (program.length < 2 || program.length > _size) {
    throw const ProgramStopped('error_malbolge_length');
  }
  for (var i = 0; i < program.length; i++) {
    final value = program.codeUnitAt(i);
    if (value > 126 ||
        !_meanings.containsKey(_commands[(value - 33 + i) % 94])) {
      throw const ProgramStopped('error_malbolge_program');
    }
  }
  final memory = List.filled(_size, 0)..setAll(0, program.codeUnits);
  for (var i = program.length; i < _size; i++) {
    memory[i] = _operation(memory[i - 1], memory[i - 2]);
  }

  var a = 0;
  var c = 0;
  var d = 0;
  var read = 0;
  while (true) {
    if (run.step()) await run.pause();
    if (strict && !_printable(memory[c])) throw ProgramStopped.command;
    final command = _commands[(memory[c] - 33 + c) % 94];
    if (trace != null && trace.length < programTraceLimit) {
      trace.add((
        position: c,
        command: command,
        meaning: _meanings[command] ?? 'nop',
      ));
    }
    switch (command) {
      case 'j':
        d = memory[d];
      case 'i':
        c = memory[d];
      case '*':
        a = memory[d] = _rotate(memory[d]);
      case 'p':
        a = memory[d] = _operation(a, memory[d]);
      case '<':
        run.writeCode(a % 256);
      case '/':
        if (read >= input.length) throw ProgramStopped.noInput;
        // Der Speicher fasst nur Werte unter 59049.
        a = input.codeUnitAt(read++) % _size;
      case 'v':
        return;
    }
    if (_printable(memory[c])) {
      memory[c] = _encryption.codeUnitAt(memory[c] - 33);
    } else if (strict) {
      throw ProgramStopped.command;
    }
    c = (c + 1) % _size;
    d = (d + 1) % _size;
  }
}

/// Kann der Generator dieses Zeichen ausgeben?
bool malbolgePossible(int character) =>
    character < 154 || character > 208 && character < 256;

/// Sucht ein Programm, das [text] ausgibt; `null`, wenn es zu lang wird.
Future<String?> generateMalbolge(
  String text,
  Future<void> Function() pause,
) async {
  final generator = _Generator();
  for (final character in text.codeUnits) {
    if (!await generator.add(character, pause)) return null;
  }
  return generator.finish();
}

final class _Generator {
  _Generator() {
    // Sprung an die Stelle 98, die dabei verschlüsselt wird. Danach steht der
    // Datenzeiger immer 98 Stellen vor dem Programmzeiger.
    _program[0] = _running[0] = 98;
    for (var i = 1; i < 99; i++) {
      _put('o', i);
    }
  }

  final _program = List.filled(_size, 0);

  /// Der Speicher, wie ihn das laufende Programm vorfindet.
  final _running = List.filled(_size, 0);
  int _position = 99;
  int _a = 0;

  void _put(String command, int position) {
    final value = (_commands.indexOf(command) - position) % 94 + 33;
    _program[position] = value;
    _running[position] = position < 98
        ? value
        : _encryption.codeUnitAt(value - 33);
  }

  Future<bool> add(int character, Future<void> Function() pause) async {
    final length = _a == character ? 0 : await _search(character, pause);
    if (length == null || _position + length >= _size - 1) return false;
    _position += length;
    _put('<', _position++);
    return true;
  }

  /// Sucht die kürzeste Folge `o… *? o… p? o… p` oder `o… *`, nach der das
  /// Zeichen im Register A steht, und nennt ihre Länge.
  Future<int?> _search(int character, Future<void> Function() pause) async {
    final start = _position;
    for (var size = 1; size <= 700 && size + start < _size; size++) {
      await pause();
      for (var turn = -1; turn < size; turn++) {
        for (var first = turn + 1; first == turn + 1 || first < size; first++) {
          var a = _a;
          for (var i = start; i < start + size; i++) {
            _put('o', i);
          }
          if (turn >= 0) {
            _put('*', start + turn);
            a = _rotate(_running[start + turn - 98]);
          }
          if (first < size - 1) {
            _put('p', start + first);
            a = _operation(a, _running[start + first - 98]);
          }
          if (turn < size - 1) {
            _put('p', start + size - 1);
            a = _operation(a, _running[start + size - 1 - 98]);
          }
          if (a % 256 == character) {
            _a = a;
            return size;
          }
        }
      }
    }
    return null;
  }

  String finish() {
    _put('v', _position);
    return String.fromCharCodes(_program.take(_position + 1));
  }
}
