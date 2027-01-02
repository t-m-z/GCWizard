/// Formeln lesen und ausrechnen (COMP-013, ADR-0016): Text → Syntaxbaum → Wert.
///
/// Die Schreibweise ist die der alten App: `+ - * / % ^ !`, Klammern,
/// Konstanten wie `pi` und Funktionen wie `cs(123)` oder `round(1.25, 1)`.
/// Variablen setzt `formula_mask.dart` vorher als Text ein, denn mit A = 3 und
/// B = 20 heißt `AB` 320.
///
/// Ganze Zahlen rechnen genau (`BigInt`), solange das Ergebnis ganz bleibt. Alles
/// andere rechnet als Kommazahl mit rund 16 gültigen Ziffern.
library;

import 'dart:math';

import '../crosstotals/crosstotals.dart';
import '../text/text.dart';

/// Ein Teil des Syntaxbaums.
sealed class FormulaNode {
  const FormulaNode();
}

final class FormulaNumber extends FormulaNode {
  final double value;

  /// Der genaue Wert, wenn eine ganze Zahl in der Formel steht.
  final BigInt? whole;
  const FormulaNumber(this.value, [this.whole]);
}

final class FormulaText extends FormulaNode {
  final String text;
  const FormulaText(this.text);
}

/// Rechenzeichen mit einem (`-`, `+`, `!`) oder zwei Teilen.
final class FormulaOperation extends FormulaNode {
  final String operator;
  final List<FormulaNode> parts;
  const FormulaOperation(this.operator, this.parts);
}

final class FormulaCall extends FormulaNode {
  final String function;
  final List<FormulaNode> arguments;
  const FormulaCall(this.function, this.arguments);
}

/// `e` fehlt: So heißt oft eine Variable. Es gilt nur als `e(1)` und `e^1`.
const formulaConstants = <String, double>{
  'ln10': ln10,
  'ln2': ln2,
  'log2e': log2e,
  'log10e': log10e,
  'pi': pi,
  'π': pi,
  '\u220F': pi,
  '\u1D28': pi,
  'phi': _phi,
  'φ': _phi,
  '\u03D5': _phi,
  '\u0278': _phi,
  'sqrt1_2': sqrt1_2,
  'sqrt2': sqrt2,
  'sqrt3': 1.7320508075688772,
  'sqrt5': 2.23606797749979,
};

const _phi = 1.618033988749895;

/// Funktionen, die Zahlen nehmen; `null` heißt: falsche Zahl von Werten.
final Map<String, double? Function(List<double>)> _functions = {
  'sqrt': _one(sqrt),
  'nrt': _two((degree, x) => pow(x, 1 / degree).toDouble()),
  'sin': _one(sin),
  'cos': _one(cos),
  'tan': _one(tan),
  'arcsin': _one(asin),
  'arccos': _one(acos),
  'arctan': _one(atan),
  'sindeg': _one((x) => sin(x * pi / 180)),
  'cosdeg': _one((x) => cos(x * pi / 180)),
  'tandeg': _one((x) => tan(x * pi / 180)),
  'arcsindeg': _one((x) => asin(x) * 180 / pi),
  'arccosdeg': _one((x) => acos(x) * 180 / pi),
  'arctandeg': _one((x) => atan(x) * 180 / pi),
  'log': _two((base, x) => log(x) / log(base)),
  'ln': _one(log),
  'e': _one(exp),
  'abs': _one((x) => x.abs()),
  'floor': _one((x) => x.floorToDouble()),
  'ceil': _one((x) => x.ceilToDouble()),
  'sgn': _one((x) => x.sign),
  'min': (x) => x.isEmpty ? null : x.reduce(min),
  'max': (x) => x.isEmpty ? null : x.reduce(max),
  'cs': (x) => _crossSum(x, crossSumOf),
  'csi': (x) => _crossSum(x, crossSumIteratedOf),
  'round': _round,
  'nth': _digits,
};

/// Dieselben Funktionen für lauter ganze Zahlen, ohne Umweg über Kommazahlen.
/// Was hier fehlt oder `null` ergibt, rechnet [_functions].
final Map<String, BigInt? Function(List<BigInt>)> _wholeFunctions = {
  'abs': _oneWhole((x) => x.abs()),
  'floor': _oneWhole((x) => x),
  'ceil': _oneWhole((x) => x),
  'sgn': _oneWhole((x) => BigInt.from(x.sign)),
  'min': (x) => x.isEmpty ? null : x.reduce((a, b) => a < b ? a : b),
  'max': (x) => x.isEmpty ? null : x.reduce((a, b) => a > b ? a : b),
  'cs': (x) => x.isEmpty ? null : crossSumOf(_sum(x)),
  'csi': (x) => x.isEmpty ? null : crossSumIteratedOf(_sum(x)),
  'round': (x) => x.length == 1 || x.length == 2 ? x[0] : null,
  'nth': (x) => switch (x) {
    [final value] => value,
    [final value, final start] => BigInt.tryParse(
      _digitsOf('$value', start.toInt(), null),
    ),
    [final value, final start, final end] => BigInt.tryParse(
      _digitsOf('$value', start.toInt(), end.toInt()),
    ),
    _ => null,
  },
};

BigInt? Function(List<BigInt>) _oneWhole(BigInt Function(BigInt) f) =>
    (x) => x.length == 1 ? f(x[0]) : null;

BigInt _sum(List<BigInt> values) => values.fold(BigInt.zero, (a, b) => a + b);

/// Funktionen, die einen Text in Anführungszeichen nehmen.
final Map<String, double Function(String)> _textFunctions = {
  'bww': _wordValue,
  'av': _wordValue,
  'len': (text) => text.length.toDouble(),
};

/// Namen aller Funktionen, lange zuerst.
final List<String> formulaFunctions = [
  ..._functions.keys,
  ..._textFunctions.keys,
]..sort((a, b) => b.length - a.length);

double? Function(List<double>) _one(double Function(double) f) =>
    (x) => x.length == 1 ? f(x[0]) : null;

double? Function(List<double>) _two(double Function(double, double) f) =>
    (x) => x.length == 2 ? f(x[0], x[1]) : null;

double? _crossSum(List<double> values, BigInt Function(BigInt) calculate) {
  if (values.isEmpty || values.any((v) => !v.isFinite)) return null;
  return calculate(sum([for (final v in values) v.toInt()])).toDouble();
}

double? _round(List<double> x) {
  if (x.isEmpty || x.length > 2 || x.any((v) => !v.isFinite)) return null;
  final places = x.length > 1 ? x[1].toInt() : 0;
  if (places <= 0) return x[0].roundToDouble();
  if (places > 15) return x[0];
  final factor = pow(10.0, places);
  return (x[0] * factor).roundToDouble() / factor;
}

/// `nth(1234, 2)` ist die zweite Ziffer, `nth(1234, 2, 3)` sind die Ziffern
/// zwei bis drei; ein Komma zählt als Stelle.
double? _digits(List<double> x) {
  if (x.isEmpty || x.length > 3 || x.any((v) => !v.isFinite)) return null;
  if (x.length == 1) return x[0];
  final text = x[0] == x[0].truncateToDouble()
      ? '${BigInt.from(x[0])}'
      : '${x[0]}';
  final digits = _digitsOf(
    text,
    x[1].toInt(),
    x.length > 2 ? x[2].toInt() : null,
  );
  // Ein Punkt am Rand: „.1“ heißt 0,1 und „.“ heißt 0.
  return double.tryParse('0$digits'.replaceFirst(RegExp(r'\.$'), ''));
}

/// Die Stellen [from] bis [to] von [text], gezählt ab 1; mindestens eine.
String _digitsOf(String text, int from, int? to) {
  final start = (from - 1).clamp(0, text.length - 1);
  final end = to != null && to > from
      ? max(min(to, text.length), start + 1)
      : start + 1;
  return text.substring(start, end);
}

/// Buchstabenwortwert: A = 1 bis Z = 26, Ziffern zählen mit ihrem Wert.
double _wordValue(String text) =>
    toUpperCaseWithSZ(text).codeUnits
        .fold(0, (sum, unit) => sum + _letterValue(unit))
        .toDouble();

int _letterValue(int unit) {
  if (unit >= 0x41 && unit <= 0x5A) return unit - 0x40;
  return unit >= 0x30 && unit <= 0x39 ? unit - 0x30 : 0;
}

/// Höchstens zwölf Stellen nach dem Punkt, ohne Nullen am Ende.
String formatFormulaValue(double value) {
  if (value.abs() >= 1e21) return '${BigInt.from(value)}';
  final text = value.toStringAsFixed(12);
  if (!text.contains('.')) return text;
  final short = text.replaceFirst(RegExp(r'\.?0+$'), '');
  return short == '-0' ? '0' : short;
}

/// Ersetzt andere Leerzeichen, Anführungszeichen und Striche durch die
/// üblichen, Zeichen für Zeichen.
String normalizeFormulaCharacters(String text) => text
    .replaceAll(
      RegExp(
        '[\t\u000B\u00A0\u1680\u2000-\u2005\u2007-\u200A\u202F\u205F\u3000]',
      ),
      ' ',
    )
    .replaceAll(RegExp('[„‟”“«»]'), '"')
    .replaceAll(RegExp('[‛‚’‘]'), "'")
    .replaceAll(RegExp('[—–˗−‒]'), '-');

const _superscripts = '⁰¹²³⁴⁵⁶⁷⁸⁹';

/// Andere Mal- und Geteiltzeichen und hochgestellte Zahlen in der üblichen
/// Schreibweise.
String normalizeFormulaOperators(String text) => text
    .replaceAll(RegExp('[:÷⁄]'), '/')
    .replaceAll(RegExp('[×•·᛫⦁●∘◦]'), '*')
    .replaceAllMapped(
      RegExp('[$_superscripts]+'),
      (match) => '^${match[0]!.split('').map(_superscripts.indexOf).join()}',
    );

/// Der Wert von [formula] als Text oder `null`, wenn sie sich nicht berechnen
/// lässt. Besteht sie nur aus Texten in Anführungszeichen, ist es dieser Text.
String? evaluateFormula(String formula) {
  final node = parseFormula(formula);
  if (node == null) return null;
  if (node case FormulaText(:final text)) return text;
  final value = _evaluate(node);
  return switch (value) {
    final BigInt whole => '$whole',
    final double value when value.isFinite => formatFormulaValue(value),
    _ => null,
  };
}

/// Der Syntaxbaum zu [formula] oder `null` bei einem Schreibfehler.
FormulaNode? parseFormula(String formula) {
  try {
    return _Parser(
      normalizeFormulaOperators(normalizeFormulaCharacters(formula)),
    ).parse();
  } on FormatException {
    return null;
  }
}

/// Größere ganze Zahlen (rund 1200 Stellen) werden nicht mehr genau gerechnet.
const _maxBits = 4096;

/// Eine Kommazahl, die eine ganze Zahl ist, rechnet als solche weiter: `2.5*2`
/// ist 5. Ab 2^53 kennt sie ihre letzten Stellen nicht mehr und bleibt.
Object _tidy(double value) =>
    value.abs() <= 0x1FFFFFFFFFFFFF && value == value.truncateToDouble()
    ? BigInt.from(value)
    : value;

Object _limited(BigInt value) =>
    value.bitLength > _maxBits ? value.toDouble() : value;

double _toDouble(Object value) =>
    value is BigInt ? value.toDouble() : value as double;

/// Der Wert als `BigInt` oder `double`.
Object? _evaluate(FormulaNode node) {
  switch (node) {
    case FormulaNumber(:final value, :final whole):
      return whole == null ? _tidy(value) : _limited(whole);
    case FormulaText():
      return null;
    case FormulaCall(:final function, :final arguments):
      if (_textFunctions[function] case final calculate?) {
        return switch (arguments) {
          [FormulaText(:final text)] => _tidy(calculate(text)),
          _ => null,
        };
      }
      final values = _evaluateAll(arguments);
      if (values == null) return null;
      if (values.every((value) => value is BigInt)) {
        final whole = _wholeFunctions[function]?.call(values.cast());
        if (whole != null) return whole;
      }
      final value = _functions[function]!([...values.map(_toDouble)]);
      return value == null ? null : _tidy(value);
    case FormulaOperation(operator: '^', parts: [final base, final exponent]):
      final value = _evaluate(base);
      return value == null ? null : _power(value, exponent);
    case FormulaOperation(:final operator, :final parts):
      final values = _evaluateAll(parts);
      return switch ((operator, values)) {
        ('!', [final a]) => _factorial(a),
        ('+', [final a]) => a,
        ('-', [final BigInt a]) => -a,
        ('-', [final a]) => -_toDouble(a),
        (_, [final BigInt a, final BigInt b]) => _whole(operator, a, b),
        (_, [final a, final b]) => _tidy(
          _decimal(operator, _toDouble(a), _toDouble(b)),
        ),
        _ => null,
      };
  }
}

Object _whole(String operator, BigInt a, BigInt b) => switch (operator) {
  '+' => _limited(a + b),
  '-' => _limited(a - b),
  '*' => _limited(a * b),
  '/' when b != BigInt.zero && a.remainder(b) == BigInt.zero => a ~/ b,
  '%' when b != BigInt.zero => a % b,
  _ => _decimal(operator, a.toDouble(), b.toDouble()),
};

double _decimal(String operator, double a, double b) => switch (operator) {
  '+' => a + b,
  '-' => a - b,
  '*' => a * b,
  '/' => a / b,
  _ => a % b,
};

List<Object>? _evaluateAll(List<FormulaNode> nodes) {
  final values = <Object>[];
  for (final node in nodes) {
    final value = _evaluate(node);
    if (value == null) return null;
    values.add(value);
  }
  return values;
}

/// Bei negativer Basis hilft ein geschriebener Bruch im Exponenten: `(-8)^(2/3)`
/// ist die dritte Wurzel aus 64.
Object? _power(Object base, FormulaNode exponent) {
  final value = _evaluate(exponent);
  if (base is BigInt && value is BigInt && !value.isNegative) {
    // 0, 1 und -1 bleiben auch mit riesigen Exponenten klein.
    if (base.abs() <= BigInt.one) {
      if (value == BigInt.zero) return BigInt.one;
      return value.isEven ? base * base : base;
    }
    if (value <= BigInt.from(_maxBits)) {
      // So lang wird die Zahl ungefähr; erst dann lohnt das Rechnen.
      final bits = base.abs().bitLength * value.toInt();
      if (bits <= 2 * _maxBits) return _limited(base.pow(value.toInt()));
    }
  }
  final number = _toDouble(base);
  if (number < 0) {
    switch (exponent) {
      case FormulaOperation(operator: '/', parts: [final above, final below]):
        final power = _power(base, above);
        final root = _evaluate(below);
        if (power == null || root == null) return null;
        return _tidy(pow(_toDouble(power), 1 / _toDouble(root)).toDouble());
      case FormulaOperation(operator: '-', parts: [final positive]):
        final power = _power(base, positive);
        return power == null ? null : _tidy(1 / _toDouble(power));
      default:
    }
  }
  return value == null ? null : _tidy(pow(number, _toDouble(value)).toDouble());
}

Object? _factorial(Object value) {
  final number = _toDouble(value);
  if (number < 0 || !number.isFinite) return null;
  var product = BigInt.one;
  // Was zu lang wird, ist auch für eine Kommazahl zu groß.
  for (var i = 2; i <= number.round(); i++) {
    product *= BigInt.from(i);
    if (product.bitLength > _maxBits) return double.infinity;
  }
  return product;
}

/// Von schwach nach stark bindend. `!` bindet schwächer als `^` und `%` stärker
/// als `*`, wie in der alten App.
const _operators = ['+-', '*/', '%'];

final _number = RegExp(r'\d+(\.\d+)?');
final _name = RegExp(r'[a-zπφ∏ᴨϕɸ][a-z0-9_]*');

final class _Parser {
  _Parser(this._text);

  final String _text;
  int _index = 0;

  FormulaNode parse() {
    final node = _strings() ?? _binary(0);
    _skipSpaces();
    if (_index < _text.length) _fail();
    return node;
  }

  Never _fail() => throw FormatException('formula', _text, _index);

  void _skipSpaces() {
    while (_index < _text.length && _text[_index].trim().isEmpty) {
      _index++;
    }
  }

  String? _peek() {
    _skipSpaces();
    return _index < _text.length ? _text[_index] : null;
  }

  bool _take(String character) {
    if (_peek() != character) return false;
    _index++;
    return true;
  }

  /// Ein oder mehrere Texte hintereinander, auch in runden Klammern.
  FormulaText? _strings() {
    final start = _index;
    final open = _take('(');
    final text = StringBuffer();
    var found = false;
    while (true) {
      final quote = _peek();
      if (quote != '"' && quote != "'") break;
      final end = _text.indexOf(quote!, _index + 1);
      if (end < 0) _fail();
      text.write(_text.substring(_index + 1, end));
      _index = end + 1;
      found = true;
    }
    if (!found || open && !_take(')')) {
      _index = start;
      return null;
    }
    return FormulaText(text.toString());
  }

  FormulaNode _binary(int level) {
    if (level == _operators.length) return _prefixed();
    var left = _binary(level + 1);
    while (true) {
      final operator = _peek();
      if (operator == null || !_operators[level].contains(operator)) {
        return left;
      }
      _index++;
      left = FormulaOperation(operator, [left, _binary(level + 1)]);
    }
  }

  FormulaNode _prefixed() {
    final sign = _peek();
    if (sign == '-' || sign == '+') {
      _index++;
      return FormulaOperation(sign!, [_prefixed()]);
    }
    var node = _raised();
    while (_take('!')) {
      node = FormulaOperation('!', [node]);
    }
    return node;
  }

  FormulaNode _raised() {
    final base = _primary();
    if (!_take('^')) return base;
    final exponent = _exponent();
    return base is FormulaNumber && base.value == e
        ? FormulaCall('e', [exponent])
        : FormulaOperation('^', [base, exponent]);
  }

  FormulaNode _exponent() {
    final sign = _peek();
    if (sign != '-' && sign != '+') return _raised();
    _index++;
    return FormulaOperation(sign!, [_exponent()]);
  }

  FormulaNode _primary() {
    for (final (open, close) in const [('(', ')'), ('{', '}')]) {
      if (_take(open)) {
        final node = _binary(0);
        if (!_take(close)) _fail();
        return node;
      }
    }
    _skipSpaces();
    if (_number.matchAsPrefix(_text, _index) case final match?) {
      _index = match.end;
      final text = match[0]!;
      return FormulaNumber(double.parse(text), BigInt.tryParse(text));
    }
    final lower = _text.toLowerCase();
    final match = lower.length == _text.length
        ? _name.matchAsPrefix(lower, _index)
        : null;
    if (match == null) _fail();
    final name = match[0]!;
    _index = match.end;
    if (_peek() == '(' && formulaFunctions.contains(name)) return _call(name);
    if (formulaConstants[name] case final value?) return FormulaNumber(value);
    if (name == 'e' && _peek() == '^') return const FormulaNumber(e);
    _fail();
  }

  FormulaNode _call(String name) {
    _take('(');
    final arguments = <FormulaNode>[];
    if (!_take(')')) {
      do {
        arguments.add(_strings() ?? _binary(0));
      } while (_take(','));
      if (!_take(')')) _fail();
    }
    return FormulaCall(name, arguments);
  }
}
