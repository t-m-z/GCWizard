/// Werte in einem Skript: `int`, [Real], `String` und [ScriptList].
library;

import 'dart:math';

/// Ein Fehler im Skript. [code] ist der Textschlüssel des Grundes.
final class ScriptError implements Exception {
  const ScriptError(this.code);

  static const syntax = ScriptError('error_script_syntax');
  static const parentheses = ScriptError('error_script_parentheses');
  static const noExpression = ScriptError('error_script_no_expression');
  static const division = ScriptError('error_script_division');
  static const equalSign = ScriptError('error_script_equal_sign');
  static const duplicateLabel = ScriptError('error_script_duplicate_label');
  static const label = ScriptError('error_script_label');
  static const thenExpected = ScriptError('error_script_then');
  static const toExpected = ScriptError('error_script_to');
  static const nextWithoutFor = ScriptError('error_script_next');
  static const returnWithoutGosub = ScriptError('error_script_return');
  static const untilWithoutRepeat = ScriptError('error_script_until');
  static const wendWithoutWhile = ScriptError('error_script_wend');
  static const outsideBlock = ScriptError('error_script_outside_block');
  static const missingEndif = ScriptError('error_script_missing_endif');
  static const missingEndswitch = ScriptError('error_script_missing_endswitch');
  static const missingNext = ScriptError('error_script_missing_next');
  static const missingUntil = ScriptError('error_script_missing_until');
  static const missingWend = ScriptError('error_script_missing_wend');
  static const quote = ScriptError('error_script_quote');
  static const type = ScriptError('error_script_type');
  static const textOperation = ScriptError('error_script_text_operation');
  static const argumentCount = ScriptError('error_script_argument_count');
  static const argument = ScriptError('error_script_argument');
  static const data = ScriptError('error_script_data');
  static const screen = ScriptError('error_script_screen');
  static const latitude = ScriptError('error_script_latitude');
  static const longitude = ScriptError('error_script_longitude');
  static const range = ScriptError('error_script_range');
  static const base = ScriptError('error_script_base');
  static const encoded = ScriptError('error_script_encoded');
  static const hash = ScriptError('error_script_hash');
  static const hashBits = ScriptError('error_script_hash_bits');
  static const coordinateFormat = ScriptError('error_script_coordinate_format');
  static const list = ScriptError('error_script_list');
  static const endOfFile = ScriptError('error_script_end_of_file');
  static const tooLarge = ScriptError('error_script_too_large');

  final String code;
}

/// Eine Kommazahl. Eine eigene Klasse, weil `1.0` im Browser auch ein `int` ist:
/// Skripte sollen dort dasselbe ausgeben wie auf dem Handy.
final class Real {
  const Real(this.value);

  static const zero = Real(0);
  static const one = Real(1);

  final double value;

  @override
  bool operator ==(Object other) => other is Real && other.value == value;

  @override
  int get hashCode => value.hashCode;

  /// Immer mit Nachkommastelle, auch im Browser: `2.0`.
  @override
  String toString() {
    final text = '$value';
    return RegExp('[.eINy]').hasMatch(text) ? text : '$text.0';
  }
}

/// So viele Zeichen hat ein Text höchstens, so viele Einträge eine Liste.
const maxScriptSize = 1000000;

/// Eine Liste. Zuweisungen kopieren sie nicht.
final class ScriptList {
  ScriptList([List<Object>? items]) : items = items ?? [];

  List<Object> items;

  void add(Object value) {
    if (items.length >= maxScriptSize) throw ScriptError.tooLarge;
    items.add(value);
  }

  void addAll(ScriptList other) {
    if (items.length + other.items.length > maxScriptSize) {
      throw ScriptError.tooLarge;
    }
    // Eine Kopie: Eine Liste darf an sich selbst angehängt werden.
    items.addAll([...other.items]);
  }

  @override
  String toString() {
    final buffer = StringBuffer();
    _write(buffer, []);
    return '$buffer';
  }

  void _write(StringBuffer buffer, List<ScriptList> open) {
    if (open.any((list) => identical(list, this))) {
      buffer.write('[...]');
      return;
    }
    open.add(this);
    buffer.write('[');
    for (final (i, item) in items.indexed) {
      if (i > 0) buffer.write(', ');
      item is ScriptList ? item._write(buffer, open) : buffer.write(item);
      if (buffer.length > maxScriptSize) throw ScriptError.tooLarge;
    }
    buffer.write(']');
    open.removeLast();
  }
}

/// Größer dürfen ganze Zahlen nicht werden, sonst werden sie zu [Real].
const _maxInt = 9.2e18;

bool isNumber(Object value) => value is int || value is Real;

double toReal(Object value) => switch (value) {
  Real() => value.value,
  int() => value.toDouble(),
  _ => throw ScriptError.type,
};

int toInteger(Object value) => value is int ? value : throw ScriptError.type;

String toText(Object value) => value is String ? value : throw ScriptError.type;

ScriptList toList(Object value) =>
    value is ScriptList ? value : throw ScriptError.list;

/// Eine ganze Zahl aus einer Rechnung mit Kommazahlen.
Object wholeNumber(double value) {
  if (!value.isFinite) throw ScriptError.range;
  return value.abs() < _maxInt ? value.toInt() : Real(value);
}

/// Eine Zahl ohne Nachkommastellen als `int`, sonst ein Fehler.
int toWhole(Object value) {
  if (value is int) return value;
  final real = toReal(value);
  if (real != real.truncateToDouble() || real.abs() >= _maxInt) {
    throw ScriptError.type;
  }
  return real.toInt();
}

String limited(String text) =>
    text.length > maxScriptSize ? throw ScriptError.tooLarge : text;

Object add(Object a, Object b) {
  if (a is int && b is int) {
    final real = a.toDouble() + b;
    return real.abs() < _maxInt ? a + b : Real(real);
  }
  if (a is String && b is String) return limited(a + b);
  if (isNumber(a) && isNumber(b)) return Real(toReal(a) + toReal(b));
  throw a is ScriptList || b is ScriptList
      ? ScriptError.type
      : ScriptError.textOperation;
}

Object subtract(Object a, Object b) {
  if (a is int && b is int) {
    final real = a.toDouble() - b;
    return real.abs() < _maxInt ? a - b : Real(real);
  }
  if (isNumber(a) && isNumber(b)) return Real(toReal(a) - toReal(b));
  throw a is ScriptList || b is ScriptList
      ? ScriptError.type
      : ScriptError.textOperation;
}

Object multiply(Object a, Object b) {
  if (a is int && b is int) {
    final real = a.toDouble() * b;
    return real.abs() < _maxInt ? a * b : Real(real);
  }
  return Real(toReal(a) * toReal(b));
}

Object divide(Object a, Object b) {
  final divisor = toReal(b), dividend = toReal(a);
  if (divisor == 0) throw ScriptError.division;
  return Real(dividend / divisor);
}

/// Der Rest ist nie negativ.
Object modulo(Object a, Object b) {
  if (a is int && b is int) {
    return b == 0 ? throw ScriptError.division : a % b;
  }
  final divisor = toReal(b), dividend = toReal(a);
  if (divisor == 0) throw ScriptError.division;
  return Real(dividend % divisor);
}

Object power(Object a, Object b) {
  final real = pow(toReal(a), toReal(b)).toDouble();
  return a is int && b is int && b >= 0 && real.abs() < _maxInt
      ? pow(a, b).toInt()
      : Real(real);
}

Object negate(Object a) => switch (a) {
  int() => -a,
  Real() => Real(-a.value),
  _ => throw ScriptError.type,
};

/// Rechnet mit 64 Bit, auch im Browser.
Object bitwise(Object a, Object b, BigInt Function(BigInt a, BigInt b) apply) =>
    apply(
      BigInt.from(toInteger(a)),
      BigInt.from(toInteger(b)),
    ).toSigned(64).toInt();

Object shift(Object a, Object b, {required bool left}) {
  final count = toInteger(b);
  if (count < 0) throw ScriptError.range;
  final value = BigInt.from(toInteger(a));
  if (count > 63) return left || value >= BigInt.zero ? 0 : -1;
  return (left ? value << count : value >> count).toSigned(64).toInt();
}

Object invert(Object a) => -toInteger(a) - 1;

/// Vergleicht zwei Zahlen oder zwei Texte.
int compare(Object a, Object b) {
  if (a is int && b is int) return a.compareTo(b);
  if (a is String && b is String) return a.compareTo(b);
  return toReal(a).compareTo(toReal(b));
}

/// `1` und `1.0` sind gleich, eine Zahl und ein Text nie.
bool same(Object a, Object b) {
  if (a is int && b is int) return a == b;
  return isNumber(a) && isNumber(b) ? toReal(a) == toReal(b) : a == b;
}

/// Dieselben Einträge mit denselben Typen in derselben Reihenfolge.
bool sameItems(ScriptList a, ScriptList b, [int depth = 0]) {
  if (identical(a, b)) return true;
  if (depth > 1000) throw ScriptError.tooLarge;
  if (a.items.length != b.items.length) return false;
  for (var i = 0; i < a.items.length; i++) {
    final x = a.items[i], y = b.items[i];
    if (x is ScriptList && y is ScriptList) {
      if (!sameItems(x, y, depth + 1)) return false;
    } else if (x is int != y is int || x != y) {
      return false;
    }
  }
  return true;
}

/// Reihenfolge beim Sortieren: Zahlen, Texte, Listen nach ihrer Länge.
int sortOrder(Object a, Object b) {
  int rank(Object value) => switch (value) {
    String() => 1,
    ScriptList() => 2,
    _ => 0,
  };
  return switch ((a, b)) {
    (ScriptList(:final items), ScriptList(items: final others)) =>
      items.length.compareTo(others.length),
    _ when rank(a) == rank(b) => compare(a, b),
    _ => rank(a).compareTo(rank(b)),
  };
}

/// Zahl aus einem Text: ganz, mit Komma oder `null`.
Object? readNumber(String text) {
  final real = double.tryParse(text);
  final whole = int.tryParse(text);
  if (whole != null && whole.abs().toDouble() < _maxInt) return whole;
  return real == null ? null : Real(real);
}
