/// Liest den Quelltext von Lua 5.1 in einen Syntaxbaum.
///
/// Gedacht für das, was `decompileLua` schreibt; ausgeführt wird nichts.
library;

import 'lua_syntax.dart';

/// Tiefer verschachtelte Programme werden abgelehnt, bevor der Stapel voll ist.
const _maxDepth = 400;

/// Der Syntaxbaum zu [source]. Wirft eine [FormatException] mit der Stelle,
/// wenn der Text kein gültiges Programm ist.
List<LuaStatement> parseLua(String source) => _Parser(source).program();

enum _Kind { name, keyword, number, string, symbol, end }

typedef _Token = ({_Kind kind, String text, int start, int end});

const _keywords = {
  'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', //
  'function', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return',
  'then', 'true', 'until', 'while',
};

/// Bindung links und rechts; rechts kleiner heißt: bindet nach rechts.
const _binary = {
  'or': (1, 1),
  'and': (2, 2),
  '<': (3, 3),
  '>': (3, 3),
  '<=': (3, 3),
  '>=': (3, 3),
  '~=': (3, 3),
  '==': (3, 3),
  '..': (5, 4),
  '+': (6, 6),
  '-': (6, 6),
  '*': (7, 7),
  '/': (7, 7),
  '%': (7, 7),
  '^': (10, 9),
};
const _unaryBinding = 8;

final _space = RegExp(r'(?:\s+|--(?!\[=*\[)[^\n]*)+');
final _name = RegExp('[A-Za-z_][A-Za-z0-9_]*');
final _number = RegExp(
  r'0[xX][0-9A-Fa-f]+|(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?',
);
final _long = RegExp(r'(?:--)?\[(=*)\[');
final _symbol = RegExp(r'\.\.\.|\.\.|[<>=~]=|[-+*/%^#<>=(){}\[\];:,.]');

final class _Parser {
  _Parser(this.source) {
    _advance();
  }

  final String source;
  int _position = 0;
  int _depth = 0;
  int _lastEnd = 0;
  _Token _token = (kind: _Kind.end, text: '', start: 0, end: 0);

  Never _fail(int at) => throw FormatException('Unexpected Lua', source, at);

  void _advance() {
    _lastEnd = _token.end;
    _token = _read();
  }

  _Token _read() {
    while (true) {
      final space = _space.matchAsPrefix(source, _position);
      if (space != null) _position = space.end;
      final long = _long.matchAsPrefix(source, _position);
      if (long == null) break;
      final start = _position;
      final close = source.indexOf(']${long[1]}]', long.end);
      if (close < 0) _fail(start);
      _position = close + long[1]!.length + 2;
      if (long[0]!.startsWith('--')) continue;
      // In langen Zeichenketten ist `\` ein gewöhnliches Zeichen, und eine
      // Zeilenschaltung direkt am Anfang zählt nicht.
      var text = source.substring(long.end, close).replaceAll(r'\', r'\\');
      if (text.startsWith('\n')) text = text.substring(1);
      return (kind: _Kind.string, text: text, start: start, end: _position);
    }
    final start = _position;
    if (start == source.length) {
      return (kind: _Kind.end, text: '', start: start, end: start);
    }
    final quote = source[start];
    if (quote == '"' || quote == "'") {
      var end = start + 1;
      while (end < source.length && source[end] != quote) {
        if (source[end] == '\n') _fail(start);
        end += source[end] == r'\' ? 2 : 1;
      }
      if (end >= source.length) _fail(start);
      _position = end + 1;
      return (
        kind: _Kind.string,
        text: source.substring(start + 1, end),
        start: start,
        end: _position,
      );
    }
    for (final (pattern, kind) in [
      (_name, _Kind.name),
      (_number, _Kind.number),
      (_symbol, _Kind.symbol),
    ]) {
      final match = pattern.matchAsPrefix(source, start);
      if (match == null) continue;
      _position = match.end;
      final text = match[0]!;
      return (
        kind: _keywords.contains(text) ? _Kind.keyword : kind,
        text: text,
        start: start,
        end: match.end,
      );
    }
    _fail(start);
  }

  bool _at(String text) =>
      _token.text == text &&
      (_token.kind == _Kind.symbol || _token.kind == _Kind.keyword);

  bool _take(String text) {
    if (!_at(text)) return false;
    _advance();
    return true;
  }

  void _expect(String text) {
    if (!_take(text)) _fail(_token.start);
  }

  T _nested<T>(T Function() read) {
    if (++_depth > _maxDepth) _fail(_token.start);
    final result = read();
    _depth--;
    return result;
  }

  String _takeName() {
    if (_token.kind != _Kind.name) _fail(_token.start);
    final name = _token.text;
    _advance();
    return name;
  }

  List<LuaStatement> program() {
    final body = _block();
    if (_token.kind != _Kind.end) _fail(_token.start);
    return body;
  }

  List<LuaStatement> _block() => _nested(() {
    final statements = <LuaStatement>[];
    while (_token.kind != _Kind.end &&
        !['end', 'else', 'elseif', 'until'].any(_at)) {
      if (_take(';')) continue;
      statements.add(_statement());
    }
    return statements;
  });

  LuaStatement _statement() {
    final start = _token.start;
    if (_take('if')) {
      final clauses = <({LuaExpression? condition, List<LuaStatement> body})>[];
      do {
        final condition = _expression();
        _expect('then');
        clauses.add((condition: condition, body: _block()));
      } while (_take('elseif'));
      if (_take('else')) clauses.add((condition: null, body: _block()));
      _expect('end');
      return LuaIf(start, _lastEnd, clauses);
    }
    if (_take('do')) return _body(start, 'do', []);
    if (_take('while')) {
      final condition = _expression();
      _expect('do');
      return _body(start, 'while', [condition]);
    }
    if (_take('repeat')) {
      final body = _block();
      _expect('until');
      final condition = _expression();
      return LuaBlock(start, _lastEnd, 'repeat', [condition], body);
    }
    if (_take('for')) {
      do {
        _takeName();
      } while (_take(','));
      if (!_take('=')) _expect('in');
      final head = _expressions();
      _expect('do');
      return _body(start, 'for', head);
    }
    if (_take('function')) {
      LuaExpression target = _nameExpression();
      while (_take('.')) {
        target = _member(target);
      }
      final isMethod = _take(':');
      if (isMethod) target = _member(target);
      final function = _function(start, isMethod: isMethod);
      return LuaAssignment(start, _lastEnd, [target], [function]);
    }
    if (_take('local')) {
      if (_take('function')) {
        final target = _nameExpression();
        final function = _function(start);
        return LuaAssignment(
          start,
          _lastEnd,
          [target],
          [function],
          isLocal: true,
        );
      }
      final targets = <LuaExpression>[_nameExpression()];
      while (_take(',')) {
        targets.add(_nameExpression());
      }
      final values = _take('=') ? _expressions() : <LuaExpression>[];
      return LuaAssignment(start, _lastEnd, targets, values, isLocal: true);
    }
    if (_take('break')) return LuaExit(start, _lastEnd, []);
    if (_take('return')) {
      final hasValues =
          _token.kind != _Kind.end &&
          ![';', 'end', 'else', 'elseif', 'until'].any(_at);
      final values = hasValues ? _expressions() : <LuaExpression>[];
      return LuaExit(start, _lastEnd, values);
    }
    final first = _suffixed();
    if (first is LuaCall && !_at('=') && !_at(',')) {
      return LuaCallStatement(first);
    }
    final targets = [first];
    while (_take(',')) {
      targets.add(_suffixed());
    }
    _expect('=');
    final values = _expressions();
    return LuaAssignment(start, _lastEnd, targets, values);
  }

  LuaBlock _body(int start, String keyword, List<LuaExpression> head) {
    final body = _block();
    _expect('end');
    return LuaBlock(start, _lastEnd, keyword, head, body);
  }

  List<LuaExpression> _expressions() {
    final list = [_expression()];
    while (_take(',')) {
      list.add(_expression());
    }
    return list;
  }

  LuaExpression _expression([int binding = 0]) => _nested(() {
    var left = _operand();
    while (true) {
      final operator = _token.text;
      if (_token.kind != _Kind.symbol && _token.kind != _Kind.keyword) break;
      final strength = _binary[operator];
      if (strength == null || strength.$1 <= binding) break;
      _advance();
      left = LuaBinary(operator, left, _expression(strength.$2));
    }
    return left;
  });

  LuaExpression _operand() {
    final (:kind, :text, :start, :end) = _token;
    if (_at('not') || _at('-') || _at('#')) {
      _advance();
      final operand = _expression(_unaryBinding);
      return LuaUnary(start, operand.end, text, operand);
    }
    if (kind == _Kind.number || ['nil', 'true', 'false', '...'].any(_at)) {
      _advance();
      return LuaConstant(start, end, text);
    }
    if (kind == _Kind.string) {
      _advance();
      return LuaString(start, end, text);
    }
    if (_at('{')) return _table();
    if (_take('function')) return _function(start);
    return _suffixed();
  }

  LuaExpression _suffixed() {
    final start = _token.start;
    LuaExpression result;
    if (_take('(')) {
      final inner = _expression();
      _expect(')');
      result = LuaParentheses(start, _lastEnd, inner);
    } else {
      result = _nameExpression();
    }
    while (true) {
      if (_take('.')) {
        result = _member(result);
      } else if (_take('[')) {
        final key = _expression();
        _expect(']');
        result = LuaIndex(start, _lastEnd, result, key);
      } else {
        final method = _take(':') ? _takeName() : null;
        final List<LuaExpression> arguments;
        if (_take('(')) {
          arguments = _at(')') ? [] : _expressions();
          _expect(')');
        } else if (_token.kind == _Kind.string || _at('{')) {
          arguments = [_operand()];
        } else if (method == null) {
          return result;
        } else {
          _fail(_token.start);
        }
        result = LuaCall(start, _lastEnd, result, method, arguments);
      }
    }
  }

  LuaName _nameExpression() {
    final start = _token.start;
    final name = _takeName();
    return LuaName(start, _lastEnd, name);
  }

  LuaIndex _member(LuaExpression target) {
    final start = _token.start;
    final name = _takeName();
    return LuaIndex(
      target.start,
      _lastEnd,
      target,
      LuaString(start, _lastEnd, name),
    );
  }

  LuaFunction _function(int start, {bool isMethod = false}) {
    final parameters = [if (isMethod) 'self'];
    _expect('(');
    while (!_at(')')) {
      if (_take('...')) break;
      parameters.add(_takeName());
      if (!_take(',')) break;
    }
    _expect(')');
    final body = _block();
    _expect('end');
    return LuaFunction(start, _lastEnd, parameters, body);
  }

  LuaTable _table() {
    final start = _token.start;
    final fields = <({LuaExpression? key, LuaExpression value})>[];
    _expect('{');
    while (!_at('}')) {
      if (_take('[')) {
        final key = _expression();
        _expect(']');
        _expect('=');
        fields.add((key: key, value: _expression()));
      } else {
        final value = _expression();
        if (value is LuaName && _take('=')) {
          final key = LuaString(value.start, value.end, value.name);
          fields.add((key: key, value: _expression()));
        } else {
          fields.add((key: null, value: value));
        }
      }
      if (!_take(',') && !_take(';')) break;
    }
    _expect('}');
    return LuaTable(start, _lastEnd, fields);
  }
}
