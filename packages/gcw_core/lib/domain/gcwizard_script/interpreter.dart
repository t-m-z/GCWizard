/// Führt ein Skript aus: ein BASIC mit Funktionen für Geocacher.
///
/// Wo die alte App ein Skript anhielt, um eine Eingabe oder eine Datei zu holen,
/// endet hier der Lauf ([ScriptResult.waitsFor]). Mit der Antwort beginnt er von
/// vorn und kommt wieder an dieselbe Stelle, weil Zufall und Uhrzeit feststehen.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../src/coordinate.dart';
import '../../src/output.dart';
import '../../src/run_contract.dart';
import 'expressions.dart';
import 'names.dart';
import 'sound.dart';
import 'state.dart';
import 'tokens.dart';
import 'values.dart';

/// Worauf ein angehaltenes Skript wartet.
enum ScriptWait { input, file }

final class ScriptResult {
  const ScriptResult({
    required this.text,
    required this.state,
    required this.files,
    required this.sound,
    required this.steps,
    this.error,
    this.waitsFor,
    this.prompt = '',
    this.position = 0,
  });

  /// Was `PRINT` geschrieben hat.
  final String text;
  final ScriptState state;

  /// Inhalt der Datei bei jedem `SAVEFILE`.
  final List<Uint8List> files;
  final ScriptSound sound;
  final int steps;

  /// Textschlüssel des Fehlers, der das Skript beendet hat.
  final String? error;
  final ScriptWait? waitsFor;

  /// Frage aus dem `INPUT`, auf das das Skript wartet.
  final String prompt;

  /// Stelle im Skript, an der es stehen blieb.
  final int position;
}

/// So viele Anweisungen führt ein Lauf höchstens aus.
const maxScriptSteps = 3000000000;

/// So viele Zeichen darf ein Skript höchstens ausgeben.
const maxScriptOutput = 100000;

Future<ScriptResult> runScript(
  String script,
  RunContext ctx, {
  String input = '',
  Uint8List? file,
  required Coordinate start,
  required int seed,
  required DateTime now,
  int maxSteps = maxScriptSteps,
}) => _Interpreter(
  script,
  ScriptState(ctx, start: start, seed: seed, now: now),
  [
    for (final word in input.split(RegExp(r'\s+')))
      if (word.isNotEmpty)
        switch (readNumber(word)) {
          null => word,
          final number => Real(toReal(number)),
        },
  ],
  file,
  maxSteps,
).run();

enum _Kind { forLoop, whileLoop, repeatLoop, switchBlock }

/// Eine offene Schleife oder Fallunterscheidung.
final class _Block {
  _Block(this.kind, this.start);

  final _Kind kind;

  /// Zeichenfolge, mit der der Block beginnt.
  final int start;

  // FOR
  late Variable variable;
  late Object target;
  late Object step;
  late int body;

  // SWITCH
  late Evaluate value;
}

final class _Wait implements Exception {
  const _Wait(this.what, [this.prompt = '']);
  final ScriptWait what;
  final String prompt;
}

final class _Interpreter {
  _Interpreter(
    String script,
    this._state,
    this._input,
    this._file,
    this._limit,
  ) {
    final (:tokens, :data) = readScript(script);
    _tokens = tokens;
    _data = data;
    _reader = ExpressionReader(tokens, _state);
  }

  final ScriptState _state;
  final List<Object> _input;
  final Uint8List? _file;
  final int _limit;
  late final List<Token> _tokens;
  late final List<Object> _data;
  late final ExpressionReader _reader;

  final _output = StringBuffer();
  final _files = <Uint8List>[];
  final _sound = ScriptSound();

  final _labels = <String, int>{};

  /// Ende eines Blocks zu seinem Anfang und umgekehrt.
  final _partner = <int, int>{};

  /// Von `IF`, `ELSEIF`, `ELSE`, `SWITCH`, `CASE` zum nächsten Zweig.
  final _nextBranch = <int, int>{};

  final _blocks = <_Block>[];
  final _calls = <({int back, int blocks})>[];
  int _i = 0;
  int _nextInput = 0;
  int _nextData = 0;

  Token get _token => _tokens[_i];

  Future<ScriptResult> run() async {
    var steps = 0;
    var started = 0;
    ScriptResult result({
      String? error,
      ScriptWait? waitsFor,
      String prompt = '',
    }) => ScriptResult(
      text: '$_output',
      state: _state,
      files: _files,
      sound: _sound,
      steps: steps,
      error: error,
      waitsFor: waitsFor,
      prompt: prompt,
      position: _tokens[started].start,
    );

    try {
      started = _readStructure() ?? 0;
      if (started > 0) throw ScriptError.duplicateLabel;
      while (true) {
        started = _i;
        if (!_statement()) return result();
        if (_state.pending case final pending?) {
          _state.pending = null;
          await pending();
        }
        if (++steps >= _limit) {
          return result(error: 'error_program_steps');
        }
        if (steps % 8192 == 0) {
          if (steps % 1048576 == 0 && _output.isNotEmpty) {
            _state.ctx.partial(TextOutput('$_output'));
          }
          await _state.ctx.checkpoint();
        }
      }
    } on ScriptError catch (error) {
      return result(error: error.code);
    } on _Wait catch (wait) {
      return result(waitsFor: wait.what, prompt: wait.prompt);
    }
  }

  // Aufbau des Skripts

  /// Sucht Zeilennummern und zusammengehörige Befehle. Liefert die Stelle einer
  /// doppelten Zeilennummer.
  int? _readStructure() {
    final open = <String, List<int>>{};
    List<int> stack(String name) => open[name] ??= [];
    const ends = {
      'next': 'for',
      'wend': 'while',
      'until': 'repeat',
      'endswitch': 'switch',
      'endif': 'if',
    };
    // Zuletzt gesehener Zweig je offenem IF oder SWITCH.
    final branches = <String, List<int>>{'if': [], 'switch': []};
    int? duplicate;
    for (var i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      if (token.type == TokenType.number && _startsLine(i)) {
        if (_labels.containsKey(token.text)) duplicate ??= i;
        _labels[token.text] ??= i + 1;
      }
      if (token.type != TokenType.keyword) continue;
      final word = token.text;
      final begin = ends[word];
      if (begin != null) {
        if (stack(begin).isEmpty) continue;
        final start = stack(begin).removeLast();
        _partner[start] = i;
        _partner[i] = start;
        if (branches[begin] case final last?) {
          _nextBranch[last.removeLast()] = i;
        }
      } else if (ends.containsValue(word)) {
        stack(word).add(i);
        branches[word]?.add(i);
      } else if (const {
            'elseif': 'if',
            'else': 'if',
            'case': 'switch',
            'default': 'switch',
          }[word]
          case final owner? when branches[owner]!.isNotEmpty) {
        _nextBranch[branches[owner]!.removeLast()] = i;
        branches[owner]!.add(i);
        _partner[i] = stack(owner).last;
      }
    }
    return duplicate;
  }

  bool _startsLine(int i) => i == 0 || _tokens[i - 1].type == TokenType.lineEnd;

  void _skipLine() {
    while (!_token.endsLine) {
      _i++;
    }
  }

  // Hilfen für Anweisungen

  Object _evaluate() {
    final (:evaluate, :end) = _reader.read(_i);
    _i = end;
    return evaluate();
  }

  /// Vergleiche liefern 1.0 oder 0.0.
  bool _condition() => toReal(_evaluate()) != 0;

  bool _takeKeyword(String keyword) {
    if (!_token.isKeyword(keyword)) return false;
    _i++;
    return true;
  }

  bool _takeSymbol(String symbol) {
    if (!_token.isSymbol(symbol)) return false;
    _i++;
    return true;
  }

  Variable _variable() {
    if (_token.type == TokenType.invalid) throw ScriptError(_token.text);
    if (_token.type != TokenType.name) throw ScriptError.syntax;
    return _state.variable(_tokens[_i++].text);
  }

  /// Steht hier nichts mehr, das zur Anweisung gehört?
  bool get _ends => _token.endsLine || _token.type == TokenType.keyword;

  void _write(String text) {
    _output.write(text);
    if (_output.length > maxScriptOutput) {
      throw const ScriptError('error_program_output');
    }
  }

  // Ablauf

  /// Führt die nächste Anweisung aus. `false`: Das Skript ist zu Ende.
  bool _statement() {
    final token = _token;
    switch (token.type) {
      case TokenType.end:
        return false;
      case TokenType.lineEnd:
        _i++;
      case TokenType.number when _startsLine(_i):
        _i++;
      case TokenType.name:
        final next = _tokens[_i + 1];
        if (next.isSymbol('=')) {
          final variable = _state.variable(token.text);
          _i += 2;
          variable.value = _evaluate();
        } else if (next.isSymbol('(') &&
            scriptFunctions.containsKey(token.text.toUpperCase())) {
          _evaluate();
        } else {
          _i++;
          throw ScriptError.equalSign;
        }
      case TokenType.keyword:
        _i++;
        return _command(token.text);
      case TokenType.invalid:
        throw ScriptError(token.text);
      default:
        throw ScriptError.syntax;
    }
    return true;
  }

  bool _command(String word) {
    switch (word) {
      case 'end':
        return false;
      case 'print':
        _print();
      case 'if':
        _branch(_i - 1);
      case 'elseif' || 'else':
        // Erreicht nach einem Zweig, der lief: weiter hinter dem ENDIF.
        final start = _partner[_i - 1];
        final end = start == null ? null : _partner[start];
        _i = (end ?? (throw ScriptError.missingEndif)) + 1;
      case 'then' || 'endif' || 'rem' || 'data' || 'rnd':
        break;
      case 'for':
        _for();
      case 'next':
        _next();
      case 'while':
        _while();
      case 'wend':
        final block =
            _closing(_Kind.whileLoop) ?? (throw ScriptError.wendWithoutWhile);
        _i = block.start;
      case 'repeat':
        _open(_Block(_Kind.repeatLoop, _i - 1));
      case 'until':
        final block =
            _closing(_Kind.repeatLoop) ??
            (throw ScriptError.untilWithoutRepeat);
        if (_condition()) {
          _blocks.removeLast();
        } else {
          _i = block.start + 1;
        }
      case 'switch':
        _switch();
      case 'case':
        _case();
      case 'default':
        _closing(_Kind.switchBlock) ?? (throw ScriptError.outsideBlock);
      case 'endswitch':
        _closing(_Kind.switchBlock) ?? (throw ScriptError.outsideBlock);
        _blocks.removeLast();
      case 'break':
        if (_blocks.length <= _base) throw ScriptError.outsideBlock;
        _leave(_blocks.last);
      case 'continue':
        while (_blocks.length > _base &&
            _blocks.last.kind == _Kind.switchBlock) {
          _blocks.removeLast();
        }
        if (_blocks.length <= _base) throw ScriptError.outsideBlock;
        final block = _blocks.last;
        _i = block.kind == _Kind.whileLoop ? block.start : _end(block);
      case 'goto':
        _i = _label();
      case 'gosub':
        final target = _label();
        if (_calls.length >= 10000) throw ScriptError.tooLarge;
        _calls.add((back: _i, blocks: _blocks.length));
        _i = target;
      case 'return':
        if (_calls.isEmpty) throw ScriptError.returnWithoutGosub;
        final (:back, :blocks) = _calls.removeLast();
        _blocks.length = blocks;
        _i = back;
      case 'input':
        _readInput();
      case 'read':
        do {
          final variable = _variable();
          if (_nextData >= _data.length) throw ScriptError.data;
          variable.value = _data[_nextData++];
        } while (_takeSymbol(','));
      case 'restore':
        _nextData = 0;
      case 'dim':
        do {
          _variable().value = ScriptList();
          _takeSymbol(',');
        } while (_token.type == TokenType.name);
      case 'cls':
        _output.clear();
      case 'beep':
        final count = _ends ? 1 : toWhole(_evaluate());
        if (count < 1) throw ScriptError.range;
        _sound.beep(count);
      case 'sleep':
        // Der Lauf wartet nicht, die Pause steht nur in der Tondatei.
        final milliseconds = _ends ? 1000 : toWhole(_evaluate());
        if (milliseconds < 0) throw ScriptError.range;
        _sound.pause(milliseconds);
      case 'randomize':
        // Die Startzahl ist ein Eingabefeld.
        if (!_ends) _evaluate();
      case 'screen':
        final mode = _ends ? throw ScriptError.screen : _evaluate();
        if (mode is! int || mode < 0 || mode > 2) throw ScriptError.screen;
        _state.drawing
          ..clear()
          ..visible = mode > 0;
      case 'newfile':
        _state
          ..file = []
          ..filePosition = 0
          ..fileWritten = false;
      case 'openfile':
        _state
          ..file = [..._file ?? (throw const _Wait(ScriptWait.file))]
          ..filePosition = 0
          ..fileWritten = false;
      case 'savefile':
        if (_files.length >= 100) throw ScriptError.tooLarge;
        final wide = _state.file.any((value) => value > 255);
        _files.add(
          Uint8List.fromList(
            wide ? utf8.encode(String.fromCharCodes(_state.file)) : _state.file,
          ),
        );
      case 'version':
        _write(scriptVersion);
      case 'changelog':
        _write(scriptChangelog);
      case 'gcwizard':
        _write(scriptLogo);
      // TO, STEP
      default:
        throw ScriptError.syntax;
    }
    return true;
  }

  int _label() {
    final token = _token;
    if (token.type != TokenType.number) throw ScriptError.label;
    _i++;
    return _labels[token.text] ?? (throw ScriptError.label);
  }

  void _print() {
    var column = 0;
    var newLine = true;
    while (!_ends) {
      newLine = true;
      final next = _tokens[_i + 1];
      if (_token.type == TokenType.text && next.isSymbol('+')) {
        // Hinter einem Text darf auch eine Zahl folgen.
        _write(_token.text);
        column = 0;
        _i += 2;
        continue;
      }
      final text = '${_evaluate()}';
      _write(text);
      column += text.length;
      if (_takeSymbol(',')) {
        final spaces = 8 - column % 8;
        _write(' ' * spaces);
        column += spaces;
        newLine = false;
      } else if (_takeSymbol(';')) {
        _write(' ');
        column++;
        newLine = false;
      } else if (!_ends) {
        throw ScriptError.syntax;
      }
    }
    if (newLine) _write('\n');
  }

  void _readInput() {
    var prompt = '? ';
    if (_token.type == TokenType.text) {
      prompt = _tokens[_i++].text;
      if (!_takeSymbol(',') && !_takeSymbol(';')) throw ScriptError.syntax;
    }
    _write('$prompt\n');
    do {
      final variable = _variable();
      if (_nextInput >= _input.length) throw _Wait(ScriptWait.input, prompt);
      variable.value = _input[_nextInput++];
    } while (_takeSymbol(','));
  }

  // Zweige

  /// `IF` oder `ELSEIF` an der Stelle [start]; [_i] steht dahinter.
  void _branch(int start) {
    while (true) {
      final holds = _condition();
      if (!_takeKeyword('then')) throw ScriptError.thenExpected;
      if (holds) return;
      final next = _nextBranch[start] ?? (throw ScriptError.missingEndif);
      _i = next + 1;
      if (!_tokens[next].isKeyword('elseif')) return;
      start = next;
    }
  }

  void _switch() {
    final block = _Block(_Kind.switchBlock, _i - 1);
    if (_token.type == TokenType.name && _tokens[_i + 1].endsLine) {
      // Eine Variable zählt mit ihrem Wert beim jeweiligen CASE.
      final (:evaluate, :end) = _reader.read(_i);
      block.value = evaluate;
      _i = end;
    } else {
      final value = _evaluate();
      block.value = () => value;
    }
    _open(block);
  }

  void _case() {
    final start = _i - 1;
    final block =
        _closing(_Kind.switchBlock) ?? (throw ScriptError.outsideBlock);
    final value = _evaluate();
    if (value is ScriptList) throw ScriptError.type;
    if (same(block.value(), value)) return;
    _i = _nextBranch[start] ?? (throw ScriptError.missingEndswitch);
  }

  // Schleifen

  /// Blöcke aus dem Programmteil vor dem letzten GOSUB zählen nicht.
  int get _base => _calls.isEmpty ? 0 : _calls.last.blocks;

  void _open(_Block block) {
    // Wer mit GOTO aus einer Schleife sprang, kann sie neu beginnen.
    for (var i = _blocks.length - 1; i >= _base; i--) {
      if (_blocks[i].start == block.start) _blocks.length = i;
    }
    _blocks.add(block);
  }

  /// Der Block, den der Befehl vor [_i] schließt; alles darin ist verlassen.
  _Block? _closing(_Kind kind) {
    final start = _partner[_i - 1];
    var found = -1;
    for (var i = _blocks.length - 1; i >= _base; i--) {
      if (_blocks[i].kind != kind) continue;
      if (_blocks[i].start == start) {
        found = i;
        break;
      }
      if (found < 0) found = i;
    }
    if (found < 0) return null;
    _blocks.length = found + 1;
    return _blocks[found];
  }

  int _end(_Block block) =>
      _partner[block.start] ??
      (throw switch (block.kind) {
        _Kind.forLoop => ScriptError.missingNext,
        _Kind.whileLoop => ScriptError.missingWend,
        _Kind.repeatLoop => ScriptError.missingUntil,
        _Kind.switchBlock => ScriptError.missingEndswitch,
      });

  /// Verlässt [block] und setzt in der Zeile hinter seinem Ende fort.
  void _leave(_Block block) {
    _i = _end(block);
    _blocks.length = _blocks.lastIndexOf(block);
    _skipLine();
  }

  void _for() {
    final block = _Block(_Kind.forLoop, _i - 1)..variable = _variable();
    if (!_takeSymbol('=')) throw ScriptError.equalSign;
    final start = _evaluate();
    if (!isNumber(start)) throw ScriptError.type;
    if (!_takeKeyword('to')) throw ScriptError.toExpected;
    block
      ..target = _evaluate()
      ..step = _takeKeyword('step') ? _evaluate() : 1
      ..body = _i;
    if (!isNumber(block.target)) throw ScriptError.type;
    if (toReal(block.step) == 0) throw ScriptError.range;
    block.variable.value = start;
    _open(block);
    if (!_runs(block)) _leave(block);
  }

  static bool _runs(_Block block) {
    final order = compare(block.variable.value!, block.target);
    return toReal(block.step) > 0 ? order <= 0 : order >= 0;
  }

  void _next() {
    final block = _closing(_Kind.forLoop) ?? (throw ScriptError.nextWithoutFor);
    final value = block.variable.value!;
    if (!isNumber(value)) throw ScriptError.type;
    block.variable.value = add(value, block.step);
    if (_runs(block)) {
      _i = block.body;
    } else {
      _blocks.removeLast();
      _skipLine();
    }
  }

  void _while() {
    final block = _Block(_Kind.whileLoop, _i - 1);
    _open(block);
    if (!_condition()) _leave(block);
  }
}
