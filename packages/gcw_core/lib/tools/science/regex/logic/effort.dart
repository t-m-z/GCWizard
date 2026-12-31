/// Schätzt, ob ein regulärer Ausdruck auf einem Text zu lange braucht.
///
/// `RegExp` lässt sich nicht abbrechen, und Ausdrücke wie `(a+)+$` brauchen mit
/// jedem Zeichen doppelt so lange. Darum probiert diese Datei die Suche vorher
/// selbst durch, in derselben Reihenfolge wie `RegExp`, und zählt die Schritte.
/// Zwischendurch hält sie an, damit der Lauf abbrechbar bleibt. Die Treffer
/// selbst liefert danach `RegExp`.
///
/// Bausteine: [_Parser] übersetzt den Ausdruck in Befehle ([_Op]), [_search]
/// führt sie mit einem eigenen Stapel aus.
library;

/// So viele Schritte sind erlaubt. `RegExp` braucht dafür auf einem PC etwa eine
/// halbe Sekunde.
const regexStepLimit = 20000000;

/// Schritte zwischen zwei Haltepunkten.
const _stepsPerPause = 20000;

final _repeats = RegExp('[*+{]');

/// `true`, wenn die Suche nach allen Treffern von [pattern] in [text] höchstens
/// [limit] Schritte braucht. Schreibweisen, die nur manche Plattformen kennen,
/// etwa `(?i:…)`, werden nicht geprüft und gelten als machbar.
Future<bool> isRegexFeasible(
  RegExp pattern,
  String text, {
  required Future<void> Function() pause,
  int limit = regexStepLimit,
}) async {
  // Ohne Wiederholung ist die Arbeit je Stelle durch den Ausdruck begrenzt.
  if (!_repeats.hasMatch(pattern.pattern)) return true;
  final _Program program;
  try {
    program = _Parser(pattern).parse();
  } on _Unsupported {
    return true;
  }
  return _search(program, text, pause, limit);
}

/// Die Schreibweise ist hier nicht bekannt.
final class _Unsupported implements Exception {
  const _Unsupported();
}

enum _Kind {
  /// Ein Zeichen, das zu `test` passt.
  char,

  /// Bedingung ohne Länge: `^`, `$`, `\b`, `\B`.
  assertion,

  /// Weiter bei `a`; scheitert das, bei `b`.
  split,
  jump,

  /// Merkt sich die Stelle im Register `a`.
  save,

  /// Derselbe Text wie in der Gruppe mit den Registern `a` und `a + 1`.
  backReference,

  /// Setzt den Zähler im Register `a` auf 0.
  loopStart,

  /// Nächste Runde oder weiter bei `b`. Zähler in `a`, Rundenanfang in `a + 1`.
  loop,

  /// Eine weitere Runde ohne Prüfung.
  loopEnter,

  /// Ende einer Runde; zurück zur Schleife bei `b`.
  loopEnd,

  /// Anfang von `(?=…)`, bei `negative` von `(?!…)`. Register: `a` Stelle,
  /// `a + 1` Höhe des Stapels. `b`: Befehl nach dem Ende.
  look,
  lookEnd,
  match,
}

final class _Op {
  _Op(
    this.kind, {
    this.a = 0,
    this.b = 0,
    this.min = 0,
    this.max,
    this.flag = false,
    this.back = false,
    this.test,
    this.holds,
  });

  final _Kind kind;
  int a;
  int b;
  final int min;
  final int? max;

  /// Bei `loop`: so viel wie möglich. Bei `look`: verneint.
  final bool flag;

  /// Liest rückwärts, innerhalb von `(?<=…)`.
  final bool back;
  final _CharTest? test;
  final bool Function(String text, int at)? holds;
}

/// Passt ein Zeichen? Das entscheidet `RegExp` selbst, je Zeichen nur einmal.
final class _CharTest {
  _CharTest(String source, RegExp flags)
    : _pattern = RegExp(
        '^(?:$source)\$',
        caseSensitive: flags.isCaseSensitive,
        unicode: flags.isUnicode,
        dotAll: flags.isDotAll,
      );

  final RegExp _pattern;
  final Map<int, bool> _known = {};

  bool call(int char) =>
      _known[char] ??= _pattern.hasMatch(String.fromCharCode(char));
}

typedef _Program = ({
  List<_Op> ops,
  int registers,
  bool unicode,
  bool caseSensitive,
});

/// Ein Teil des Ausdrucks; schreibt seine Befehle, vorwärts oder rückwärts.
typedef _Node = void Function(bool back);

final class _Parser {
  _Parser(this._flags) : _source = _flags.pattern {
    // Zahl und Namen der Gruppen vorab, denn `\2` kann vor der Gruppe stehen.
    for (final match in _groupOrSkipped.allMatches(_source)) {
      if (match[1] == null) continue;
      _groups++;
      if (match[2] case final name?) _names[name] = _groups;
    }
    _registers = 2 * _groups + 2;
  }

  static final _groupOrSkipped = RegExp(
    r'\\.|\[(?:\\.|[^\]\\])*\]|(\((?!\?)|\(\?<(?![=!])([^>]*)>)',
    dotAll: true,
  );
  static final _quantifier = RegExp(r'(?:([*+?])|\{(\d+)(?:(,)(\d*))?\})(\??)');
  static final _escape = RegExp(
    r'\\(?:c[A-Za-z]|x[0-9A-Fa-f]{2}|u[0-9A-Fa-f]{4}|[0-7]{1,3}|.)',
    dotAll: true,
  );

  /// Nur mit `unicode`; sonst ist `\u{3}` dreimal „u“.
  static final _unicodeEscape = RegExp(
    r'\\(?:u\{[0-9A-Fa-f]+\}|[pP]\{[^}]*\})',
  );
  static final _class = RegExp(r'\[(?:\\.|[^\]\\])*\]', dotAll: true);

  final RegExp _flags;
  final String _source;
  final List<_Op> _ops = [];
  final Map<String, _CharTest> _tests = {};
  final Map<String, int> _names = {};
  int _groups = 0;
  int _group = 0;
  int _registers = 0;
  int _at = 0;

  _Program parse() {
    final body = _alternatives();
    if (_at != _source.length) throw const _Unsupported();
    body(false);
    _ops.add(_Op(_Kind.match));
    return (
      ops: _ops,
      registers: _registers,
      unicode: _flags.isUnicode,
      caseSensitive: _flags.isCaseSensitive,
    );
  }

  bool _take(String text) {
    if (!_source.startsWith(text, _at)) return false;
    _at += text.length;
    return true;
  }

  String? _takeMatch(RegExp pattern) {
    final match = pattern.matchAsPrefix(_source, _at);
    if (match == null) return null;
    _at = match.end;
    return match[0];
  }

  int _register(int count) {
    final first = _registers;
    _registers += count;
    return first;
  }

  _Node _alternatives() {
    final parts = [_sequence()];
    while (_take('|')) {
      parts.add(_sequence());
    }
    if (parts.length == 1) return parts.single;
    return (back) {
      final jumps = <_Op>[];
      for (final (i, part) in parts.indexed) {
        if (i == parts.length - 1) {
          part(back);
          break;
        }
        final split = _Op(_Kind.split, a: _ops.length + 1);
        _ops.add(split);
        part(back);
        final jump = _Op(_Kind.jump);
        _ops.add(jump);
        jumps.add(jump);
        split.b = _ops.length;
      }
      for (final jump in jumps) {
        jump.a = _ops.length;
      }
    };
  }

  _Node _sequence() {
    final parts = <_Node>[];
    while (_at < _source.length && _source[_at] != '|' && _source[_at] != ')') {
      parts.add(_repeated(_atom()));
    }
    return (back) {
      for (final part in back ? parts.reversed : parts) {
        part(back);
      }
    };
  }

  _Node _repeated(_Node atom) {
    final match = _quantifier.matchAsPrefix(_source, _at) as RegExpMatch?;
    if (match == null) return atom;
    _at = match.end;
    final (int min, int? max) = switch (match[1]) {
      '*' => (0, null),
      '+' => (1, null),
      '?' => (0, 1),
      _ => (
        _count(match[2]!),
        match[3] == null
            ? _count(match[2]!)
            : match[4]!.isEmpty
            ? null
            : _count(match[4]!),
      ),
    };
    final greedy = match[5]!.isEmpty;
    return (back) {
      final register = _register(2);
      _ops.add(_Op(_Kind.loopStart, a: register));
      final loop = _Op(
        _Kind.loop,
        a: register,
        min: min,
        max: max,
        flag: greedy,
      );
      final start = _ops.length;
      _ops
        ..add(loop)
        ..add(_Op(_Kind.loopEnter, a: register));
      atom(back);
      _ops.add(_Op(_Kind.loopEnd, a: register, b: start, min: min));
      loop.b = _ops.length;
    };
  }

  /// Riesige Zahlen zählen wie „sehr oft“.
  static int _count(String digits) =>
      digits.length > 9 ? 1000000000 : int.parse(digits);

  _Node _atom() {
    if (_take('(')) return _groupNode();
    if (_take('^')) {
      final lines = _flags.isMultiLine;
      return _assertion(
        (text, at) => at == 0 || lines && _isLineEnd(text.codeUnitAt(at - 1)),
      );
    }
    if (_take(r'$')) {
      final lines = _flags.isMultiLine;
      return _assertion(
        (text, at) =>
            at == text.length || lines && _isLineEnd(text.codeUnitAt(at)),
      );
    }
    if (_take(r'\b')) return _assertion(_isWordBoundary);
    if (_take(r'\B')) {
      return _assertion((text, at) => !_isWordBoundary(text, at));
    }
    if (_backReference() case final node?) return node;
    if (_flags.isUnicode) {
      if (_takeMatch(_unicodeEscape) case final source?) return _char(source);
    }
    if (_takeMatch(_class) ?? _takeMatch(_escape) case final source?) {
      return _char(source);
    }
    // Ein einzelnes Zeichen; mit `unicode` können es zwei Codeeinheiten sein.
    final char = _flags.isUnicode
        ? String.fromCharCode(_charAt(_source, _at, unicode: true))
        : _source[_at];
    _at += char.length;
    return _char(char == '.' ? char : RegExp.escape(char));
  }

  _Node _groupNode() {
    for (final (start, behind, negative) in const [
      ('?=', false, false),
      ('?!', false, true),
      ('?<=', true, false),
      ('?<!', true, true),
    ]) {
      if (!_take(start)) continue;
      final body = _alternatives();
      _close();
      return (_) {
        final register = _register(2);
        final look = _Op(_Kind.look, a: register, flag: negative);
        _ops.add(look);
        body(behind);
        _ops.add(_Op(_Kind.lookEnd, a: register, flag: negative));
        look.b = _ops.length;
      };
    }
    if (_take('?:')) {
      final body = _alternatives();
      _close();
      return body;
    }
    if (_take('?<')) {
      _at = _source.indexOf('>', _at) + 1;
    } else if (_take('?')) {
      throw const _Unsupported();
    }
    final register = 2 * ++_group;
    final body = _alternatives();
    _close();
    return (back) {
      _ops.add(_Op(_Kind.save, a: back ? register + 1 : register));
      body(back);
      _ops.add(_Op(_Kind.save, a: back ? register : register + 1));
    };
  }

  void _close() {
    if (!_take(')')) throw const _Unsupported();
  }

  static final _number = RegExp(r'\\([1-9][0-9]*)');
  static final _name = RegExp(r'\\k<([^>]*)>');

  _Node? _backReference() {
    int? group;
    if (_number.matchAsPrefix(_source, _at) case final match?) {
      final number = _count(match[1]!);
      // Ohne so viele Gruppen ist es ein Zeichen, `\1` etwa U+0001.
      if (number > _groups) return null;
      group = number;
      _at = match.end;
    } else if (_name.matchAsPrefix(_source, _at) case final match?) {
      group = _names[match[1]];
      if (group == null) return null;
      _at = match.end;
    }
    if (group == null) return null;
    return (back) =>
        _ops.add(_Op(_Kind.backReference, a: 2 * group!, back: back));
  }

  _Node _assertion(bool Function(String text, int at) holds) =>
      (_) => _ops.add(_Op(_Kind.assertion, holds: holds));

  _Node _char(String source) {
    final test = _tests[source] ??= _CharTest(source, _flags);
    return (back) => _ops.add(_Op(_Kind.char, test: test, back: back));
  }
}

bool _isLineEnd(int unit) =>
    unit == 0x0A || unit == 0x0D || unit == 0x2028 || unit == 0x2029;

bool _isWord(int unit) =>
    unit >= 0x30 && unit <= 0x39 ||
    unit >= 0x41 && unit <= 0x5A ||
    unit >= 0x61 && unit <= 0x7A ||
    unit == 0x5F;

bool _isWordBoundary(String text, int at) =>
    (at > 0 && _isWord(text.codeUnitAt(at - 1))) !=
    (at < text.length && _isWord(text.codeUnitAt(at)));

/// Das Zeichen ab [at], bei [unicode] aus beiden Hälften eines Paars.
int _charAt(String text, int at, {required bool unicode}) {
  final unit = text.codeUnitAt(at);
  if (!unicode || unit & 0xFC00 != 0xD800 || at + 1 >= text.length) return unit;
  final next = text.codeUnitAt(at + 1);
  if (next & 0xFC00 != 0xDC00) return unit;
  return 0x10000 + ((unit & 0x3FF) << 10) + (next & 0x3FF);
}

/// Das Zeichen, das vor [at] endet.
int _charBefore(String text, int at, {required bool unicode}) {
  final unit = text.codeUnitAt(at - 1);
  if (unicode &&
      at > 1 &&
      unit & 0xFC00 == 0xDC00 &&
      text.codeUnitAt(at - 2) & 0xFC00 == 0xD800) {
    return _charAt(text, at - 2, unicode: true);
  }
  return unit;
}

/// Sucht wie `RegExp.allMatches` und zählt die Schritte.
///
/// Der Stapel hält zwei Arten von Einträgen zu je zwei Zahlen: `(Befehl,
/// Stelle)` ist eine Alternative, `(-1 - Register, alter Wert)` macht beim
/// Zurückgehen ein Register rückgängig.
Future<bool> _search(
  _Program program,
  String text,
  Future<void> Function() pause,
  int limit,
) async {
  final (:ops, :registers, :unicode, :caseSensitive) = program;
  final values = List.filled(registers, -1);
  final stack = <int>[];
  void set(int register, int value) {
    stack
      ..add(-1 - register)
      ..add(values[register]);
    values[register] = value;
  }

  var steps = 0;
  var untilPause = _stepsPerPause;
  var start = 0;
  while (start <= text.length) {
    values.fillRange(0, values.length, -1);
    stack.clear();
    var pc = 0;
    var at = start;
    int? end;
    while (true) {
      if (--untilPause == 0) {
        steps += _stepsPerPause;
        if (steps >= limit) return false;
        untilPause = _stepsPerPause;
        await pause();
      }
      final op = ops[pc++];
      var ok = true;
      switch (op.kind) {
        case _Kind.char:
          if (op.back ? at == 0 : at == text.length) {
            ok = false;
          } else {
            final char = op.back
                ? _charBefore(text, at, unicode: unicode)
                : _charAt(text, at, unicode: unicode);
            ok = op.test!(char);
            final length = char > 0xFFFF ? 2 : 1;
            at += op.back ? -length : length;
          }
        case _Kind.assertion:
          ok = op.holds!(text, at);
        case _Kind.split:
          stack
            ..add(op.b)
            ..add(at);
        case _Kind.jump:
          pc = op.a;
        case _Kind.save:
          set(op.a, at);
        case _Kind.backReference:
          final from = values[op.a], to = values[op.a + 1];
          if (from >= 0 && to >= from) {
            final length = to - from;
            final begin = op.back ? at - length : at;
            ok = begin >= 0 && begin + length <= text.length;
            if (ok) {
              final wanted = text.substring(from, to);
              final found = text.substring(begin, begin + length);
              ok = caseSensitive
                  ? wanted == found
                  : wanted.toLowerCase() == found.toLowerCase();
              at = op.back ? begin : begin + length;
            }
          }
        case _Kind.loopStart:
          set(op.a, 0);
        case _Kind.loop:
          final count = values[op.a];
          final max = op.max;
          if (count < op.min) break; // weiter mit loopEnter
          if (max != null && count >= max) {
            pc = op.b;
          } else if (op.flag) {
            stack
              ..add(op.b)
              ..add(at);
          } else {
            stack
              ..add(pc)
              ..add(at);
            pc = op.b;
          }
        case _Kind.loopEnter:
          set(op.a, values[op.a] + 1);
          set(op.a + 1, at);
        case _Kind.loopEnd:
          // Eine freiwillige Runde ohne Zeichen gilt nicht.
          if (at == values[op.a + 1] && values[op.a] > op.min) {
            ok = false;
          } else {
            pc = op.b;
          }
        case _Kind.look:
          set(op.a, at);
          set(op.a + 1, stack.length + 2);
          if (op.flag) {
            stack
              ..add(op.b)
              ..add(at);
          }
        case _Kind.lookEnd:
          final height = values[op.a + 1];
          final position = values[op.a];
          if (op.flag) {
            // Der Inhalt passt, also gilt `(?!…)` nicht: alles zurück, ohne
            // die Alternative „passt nicht“ bei [height].
            while (stack.length > height + 2) {
              final value = stack.removeLast();
              final key = stack.removeLast();
              if (key < 0) values[-1 - key] = value;
            }
            stack.length = height;
            ok = false;
          } else {
            // Innen wird nichts mehr anders versucht; Register bleiben
            // umkehrbar.
            var kept = height;
            for (var i = height; i < stack.length; i += 2) {
              if (stack[i] >= 0) continue;
              stack[kept] = stack[i];
              stack[kept + 1] = stack[i + 1];
              kept += 2;
            }
            stack.length = kept;
            at = position;
          }
        case _Kind.match:
          end = at;
      }
      if (end != null) break;
      if (ok) continue;
      // Zurück zur letzten Alternative.
      var found = false;
      while (stack.isNotEmpty) {
        final value = stack.removeLast();
        final key = stack.removeLast();
        if (key >= 0) {
          pc = key;
          at = value;
          found = true;
          break;
        }
        values[-1 - key] = value;
      }
      if (!found) break;
    }
    if (end != null && end > start) {
      start = end;
    } else {
      start += start < text.length
          ? _charAt(text, start, unicode: unicode) > 0xFFFF
                ? 2
                : 1
          : 1;
    }
  }
  return true;
}
