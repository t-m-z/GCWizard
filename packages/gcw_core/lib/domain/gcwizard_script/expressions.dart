/// Ausdrücke im Skript. Jeder wird beim ersten Mal übersetzt und dann nur noch
/// ausgerechnet.
library;

import 'functions_math.dart';
import 'names.dart';
import 'state.dart';
import 'tokens.dart';
import 'values.dart';

typedef Evaluate = Object Function();

/// Ein übersetzter Ausdruck. [end] ist die erste Zeichenfolge dahinter.
typedef Expression = ({Evaluate evaluate, int end});

/// Rangfolge, vom schwächsten zum stärksten: Vergleiche, `+ -`, `* / %`, `^`,
/// die Bit-Operatoren `& | @ ← →`, Vorzeichen und `~`. Das `^` rechnet von
/// rechts, `-2 ^ 2` ist 4.
final class ExpressionReader {
  ExpressionReader(this.tokens, this.state)
    : _cache = List.filled(tokens.length, null);

  final List<Token> tokens;
  final ScriptState state;
  final List<Expression?> _cache;
  int _i = 0;

  /// Der Ausdruck, der bei [start] beginnt.
  Expression read(int start) {
    if (_cache[start] case final expression?) return expression;
    if (tokens[start].endsLine) throw ScriptError.noExpression;
    _i = start;
    final evaluate = _comparison();
    return _cache[start] = (evaluate: evaluate, end: _i);
  }

  Token get _token => tokens[_i];

  /// Das Rechenzeichen, wenn hier eines aus [symbols] steht.
  String? _take(Set<String> symbols) {
    final token = _token;
    if (token.type != TokenType.symbol || !symbols.contains(token.text)) {
      return null;
    }
    _i++;
    return token.text;
  }

  Evaluate _comparison() {
    final left = _sum();
    final symbol = _take(const {'=', '<>', '<', '>', '<=', '>='});
    if (symbol == null) return left;
    final right = _comparison();
    final test = switch (symbol) {
      '=' => (Object a, Object b) => _equal(a, b),
      '<>' => (Object a, Object b) => !_equal(a, b),
      '<' => (Object a, Object b) => _order(a, b) < 0,
      '>' => (Object a, Object b) => _order(a, b) > 0,
      '<=' => (Object a, Object b) => _order(a, b) <= 0,
      _ => (Object a, Object b) => _order(a, b) >= 0,
    };
    return () => test(left(), right()) ? Real.one : Real.zero;
  }

  static void _comparable(Object a, Object b) {
    final numbers = isNumber(a) && isNumber(b);
    if (!numbers && (a is! String || b is! String)) throw ScriptError.type;
  }

  static bool _equal(Object a, Object b) {
    _comparable(a, b);
    return same(a, b);
  }

  static int _order(Object a, Object b) {
    _comparable(a, b);
    return compare(a, b);
  }

  Evaluate _binary(
    Evaluate Function() operand,
    Map<String, Object Function(Object a, Object b)> operators,
  ) {
    var left = operand();
    while (true) {
      final symbol = _take({...operators.keys});
      if (symbol == null) return left;
      final apply = operators[symbol]!, a = left, b = operand();
      left = () => apply(a(), b());
    }
  }

  Evaluate _sum() => _binary(_product, const {'+': add, '-': subtract});

  Evaluate _product() =>
      _binary(_power, const {'*': multiply, '/': divide, '%': modulo});

  Evaluate _power() {
    final base = _bits();
    if (_take(const {'^'}) == null) return base;
    final exponent = _power();
    return () {
      final b = base(), e = exponent();
      final result = power(b, e);
      // Hoch 0 ist hier eine Kommazahl, anders als bei POW.
      return toReal(e) == 0 ? Real.one : result;
    };
  }

  Evaluate _bits() => _binary(_sign, {
    '→': (a, b) => shift(a, b, left: false),
    '←': (a, b) => shift(a, b, left: true),
    '&': (a, b) => bitwise(a, b, (a, b) => a & b),
    '|': (a, b) => bitwise(a, b, (a, b) => a | b),
    '@': (a, b) => bitwise(a, b, (a, b) => a ^ b),
  });

  Evaluate _sign() {
    final sign = _take(const {'+', '-', '~'});
    if (sign == null) return _atom();
    final value = _sign();
    return switch (sign) {
      '-' => () => negate(value()),
      '~' => () => invert(value()),
      _ => value,
    };
  }

  Evaluate _atom() {
    final token = _token;
    switch (token.type) {
      case TokenType.number:
        _i++;
        final value = token.value!;
        return () => value;
      case TokenType.text:
        _i++;
        final value = token.text;
        return () => value;
      case TokenType.name:
        _i++;
        final function = scriptFunctions[token.text.toUpperCase()];
        if (function != null && _token.isSymbol('(')) return _call(function);
        final variable = state.variable(token.text);
        final constant = scriptConstants[token.text.toUpperCase()];
        return constant != null
            ? () => variable.value ?? Real(constant)
            // Wer eine Variable zuerst liest, bekommt 0.0.
            : () => variable.value ??= Real.zero;
      case TokenType.symbol when token.text == '(':
        _i++;
        final value = _comparison();
        if (_take(const {')'}) == null) throw ScriptError.parentheses;
        return value;
      case TokenType.invalid:
        throw ScriptError(token.text);
      default:
        throw ScriptError.syntax;
    }
  }

  Evaluate _call(ScriptFunction function) {
    _i++;
    final args = <Evaluate>[];
    while (_take(const {')'}) == null) {
      if (args.isNotEmpty && _take(const {','}) == null) {
        throw ScriptError.parentheses;
      }
      args.add(_comparison());
    }
    final (:arguments, :call) = function;
    // `RND()` heißt `RND(1)`.
    if (args.isEmpty && identical(function, scriptFunctions['RND'])) {
      args.add(() => 1);
    }
    if (args.length != arguments) throw ScriptError.argumentCount;
    return switch (args) {
      [final a] => () => call(state, [a()]),
      [final a, final b] => () => call(state, [a(), b()]),
      _ => () => call(state, [for (final arg in args) arg()]),
    };
  }
}
