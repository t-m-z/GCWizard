/// Sucht Werte für die Symbole eines [WordEquations]. Verschiedene Symbole haben
/// immer verschiedene Werte.
library;

import 'dart:math';

import 'equation.dart';

/// Alle Lösungen: je Symbol sein Wert. Jeder Schritt liefert eine Lösung oder
/// `null`, damit der Lauf zwischendurch anhalten kann.
///
/// [values] sind die erlaubten Werte, [notZero] die Symbole, die nicht null sein
/// dürfen.
Iterable<List<int>?> solveWords(
  WordEquations system, {
  required List<int> values,
  Set<int> notZero = const {},
}) sync* {
  final search = _Search(system, values, notZero);
  if (!search.possible(system.equations)) return;
  final order = search.order();
  // Je Tiefe die Stelle des Werts, der als Nächstes drankommt.
  final next = [0];
  while (next.isNotEmpty) {
    final depth = next.length - 1;
    if (depth == order.length) {
      if (system.equations.every((e) => search.exactlyZero(e.term))) {
        yield [for (final low in search.low) low.toInt()];
      }
      next.removeLast();
      if (depth > 0) search.release(order[depth - 1]);
      continue;
    }
    final symbol = order[depth];
    var found = false;
    while (!found && next[depth] < values.length) {
      final value = values[next[depth]++];
      if (search.used.contains(value) ||
          value == 0 && notZero.contains(symbol)) {
        continue;
      }
      search.assign(symbol, value);
      if (search.possible(search.withSymbol[symbol])) {
        found = true;
      } else {
        search.release(symbol);
      }
    }
    if (found) {
      next.add(0);
    } else {
      next.removeLast();
      if (depth > 0) search.release(order[depth - 1]);
    }
    yield null;
  }
}

final class _Search {
  _Search(this.system, List<int> values, this.notZero)
    : _least = values.reduce(min).toDouble(),
      _most = values.reduce(max).toDouble() {
    for (var symbol = 0; symbol < system.symbols.length; symbol++) {
      low.add(0);
      high.add(0);
      _reset(symbol);
      withSymbol.add([
        for (final equation in system.equations)
          if (equation.symbols.contains(symbol)) equation,
      ]);
    }
  }

  final WordEquations system;
  final Set<int> notZero;
  final double _least, _most;

  /// Kleinster und größter möglicher Wert je Symbol; gleich, wenn er feststeht.
  final List<double> low = [], high = [];
  final Set<int> used = {};
  final List<List<WordEquation>> withSymbol = [];
  final Set<int> _fixed = {};

  void _reset(int symbol) {
    low[symbol] = notZero.contains(symbol) ? max(1, _least) : _least;
    high[symbol] = _most;
  }

  void assign(int symbol, int value) {
    low[symbol] = high[symbol] = value.toDouble();
    _fixed.add(symbol);
    used.add(value);
  }

  void release(int symbol) {
    used.remove(low[symbol].toInt());
    _fixed.remove(symbol);
    _reset(symbol);
  }

  /// Gleichungen mit wenigen offenen Symbolen zuerst. In einem Wort kommen die
  /// hinteren Stellen zuerst dran, weil sich die Endziffern prüfen lassen; beim
  /// Teilen geht das nicht, da sagen die vorderen mehr.
  List<int> order() {
    final result = <int>{};
    final open = [...system.equations];
    while (open.isNotEmpty) {
      int missing(WordEquation e) => e.symbols.difference(result).length;
      final next = open.reduce((a, b) => missing(b) < missing(a) ? b : a);
      open.remove(next);
      final words = _words(next.term).toList();
      final longest = words.fold(0, (n, word) => max(n, word.digits.length));
      for (var i = 0; i < longest; i++) {
        for (final word in words) {
          final length = word.digits.length;
          final at = next.divides ? i - (longest - length) : length - 1 - i;
          if (at >= 0 && at < length && word.digits[at] >= 0) {
            result.add(word.digits[at]);
          }
        }
      }
      result.addAll(next.symbols);
    }
    return result.toList();
  }

  static Iterable<DigitsTerm> _words(Term term) => switch (term) {
    DigitsTerm() => [term],
    OperationTerm(:final left, :final right) => _words(
      left,
    ).followedBy(_words(right)),
    _ => const [],
  };

  /// Kann der Wert jeder Gleichung noch null werden?
  bool possible(List<WordEquation> equations) {
    for (final equation in equations) {
      _range(equation.term);
      // Beim Teilen rundet der Computer; genau prüft [exactlyZero].
      if (_low > 1e-6 || _high < -1e-6) return false;
      if (!equation.divides && !_endDigitsFit(equation.term)) return false;
    }
    return true;
  }

  // Ergebnis von [_range]; als Felder, weil das sehr oft gebraucht wird.
  double _low = 0, _high = 0;

  void _range(Term term) {
    switch (term) {
      case NumberTerm(:final value):
        _low = _high = value.toDouble();
      case NameTerm(:final symbol):
        _low = low[symbol];
        _high = high[symbol];
      case DigitsTerm(:final digits):
        var least = 0.0, most = 0.0;
        for (final digit in digits) {
          least = least * 10 + (digit < 0 ? ~digit : low[digit]);
          most = most * 10 + (digit < 0 ? ~digit : high[digit]);
        }
        _low = least;
        _high = most;
      case OperationTerm(:final sign, :final left, :final right):
        _range(left);
        final a = _low, b = _high;
        _range(right);
        final c = _low, d = _high;
        switch (sign) {
          case '+':
            _low = a + c;
            _high = b + d;
          case '-':
            _low = a - d;
            _high = b - c;
          case '*':
            _corners(a * c, a * d, b * c, b * d);
          default:
            if (c <= 0 && d >= 0) {
              // Durch null: nichts bekannt, außer der Teiler ist sicher null.
              final impossible = c == 0 && d == 0;
              _low = impossible ? double.infinity : double.negativeInfinity;
              _high = double.infinity;
            } else {
              _corners(a / c, a / d, b / c, b / d);
            }
        }
    }
  }

  void _corners(double p, double q, double r, double s) {
    if (p.isNaN || q.isNaN || r.isNaN || s.isNaN) {
      _low = double.negativeInfinity;
      _high = double.infinity;
      return;
    }
    _low = min(min(p, q), min(r, s));
    _high = max(max(p, q), max(r, s));
  }

  /// Vergleicht so viele Endziffern, wie in allen Wörtern feststehen.
  bool _endDigitsFit(Term term) {
    final known = _knownDigits(term);
    if (known == 0) return true;
    // Bis sieben Stellen bleiben Produkte auch im Browser genau.
    final modulus = pow(10, min(known, 7)).toInt();
    return _remainder(term, modulus) == 0;
  }

  int _knownDigits(Term term) {
    switch (term) {
      case NumberTerm():
        return 99;
      case NameTerm(:final symbol):
        return _fixed.contains(symbol) ? 99 : 0;
      case DigitsTerm(:final digits):
        for (var i = digits.length - 1; i >= 0; i--) {
          if (digits[i] >= 0 && !_fixed.contains(digits[i])) {
            return digits.length - 1 - i;
          }
        }
        return 99;
      case OperationTerm(:final left, :final right):
        final a = _knownDigits(left);
        return a == 0 ? 0 : min(a, _knownDigits(right));
    }
  }

  int _remainder(Term term, int modulus) {
    switch (term) {
      case NumberTerm(:final value):
        return value % modulus;
      case NameTerm(:final symbol):
        return low[symbol].toInt() % modulus;
      case DigitsTerm(:final digits):
        // Offene Stellen liegen weiter vorn und fallen beim Rest weg.
        var value = 0;
        for (final digit in digits) {
          value =
              (value * 10 + (digit < 0 ? ~digit : low[digit].toInt())) %
              modulus;
        }
        return value;
      case OperationTerm(:final sign, :final left, :final right):
        final a = _remainder(left, modulus), b = _remainder(right, modulus);
        return switch (sign) {
              '+' => a + b,
              '-' => a - b,
              _ => a * b,
            } %
            modulus;
    }
  }

  /// Rechnet mit Brüchen genau nach, wenn alle Werte feststehen.
  bool exactlyZero(Term term) => _fraction(term)?.$1 == BigInt.zero;

  (BigInt, BigInt)? _fraction(Term term) {
    switch (term) {
      case NumberTerm(:final value):
        return (BigInt.from(value), BigInt.one);
      case NameTerm(:final symbol):
        return (BigInt.from(low[symbol]), BigInt.one);
      case DigitsTerm():
        _range(term);
        return (BigInt.from(_low), BigInt.one);
      case OperationTerm(:final sign, :final left, :final right):
        final first = _fraction(left), second = _fraction(right);
        if (first == null || second == null) return null;
        final (a, b) = first;
        final (c, d) = second;
        return switch (sign) {
          '+' => (a * d + c * b, b * d),
          '-' => (a * d - c * b, b * d),
          '*' => (a * c, b * d),
          _ => c == BigInt.zero ? null : (a * d, b * c),
        };
    }
  }
}
