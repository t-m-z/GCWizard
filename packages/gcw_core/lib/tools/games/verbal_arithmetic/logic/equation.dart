/// Gleichungen mit Wörtern: Text → Syntaxbaum.
library;

/// Ein Teil einer Gleichung.
sealed class Term {
  const Term();
}

final class NumberTerm extends Term {
  final int value;
  const NumberTerm(this.value);
}

/// Ein ganzes Wort steht für eine Zahl.
final class NameTerm extends Term {
  final int symbol;
  const NameTerm(this.symbol);
}

/// Jeder Buchstabe steht für eine Ziffer. Werte ab 0 sind Nummern von Symbolen,
/// `~d` ist die feste Ziffer d.
final class DigitsTerm extends Term {
  final List<int> digits;
  const DigitsTerm(this.digits);
}

/// Eines von `+ - * /`.
final class OperationTerm extends Term {
  final String sign;
  final Term left, right;
  const OperationTerm(this.sign, this.left, this.right);
}

/// Eine Gleichung, gelesen als „[term] ist null“.
final class WordEquation {
  /// Wie eingegeben, in Großbuchstaben.
  final String text;
  final Term term;
  WordEquation(this.text, this.term);

  late final Set<int> symbols = {..._symbols(term)};
  late final bool divides = _divides(term);

  static Iterable<int> _symbols(Term term) => switch (term) {
    NumberTerm() => const [],
    NameTerm(:final symbol) => [symbol],
    DigitsTerm(:final digits) => digits.where((digit) => digit >= 0),
    OperationTerm(:final left, :final right) => _symbols(
      left,
    ).followedBy(_symbols(right)),
  };

  static bool _divides(Term term) =>
      term is OperationTerm &&
      (term.sign == '/' || _divides(term.left) || _divides(term.right));
}

/// Alle Gleichungen mit ihren Symbolen.
final class WordEquations {
  final List<WordEquation> equations = [];

  /// Buchstaben oder Wörter in der Folge ihres Auftretens.
  final List<String> symbols = [];

  /// Größte Zahl, die da steht.
  int largest = 0;

  /// Liest [lines]. Danach nennt [unreadable] die erste Zeile, die keine
  /// Gleichung ist.
  WordEquations(List<String> lines, {required bool letters}) {
    for (final line in lines) {
      final text = line.trim().toUpperCase();
      final term = _Reader(this, _normalized(text), letters: letters).read();
      if (term == null) {
        unreadable = line.trim();
        return;
      }
      equations.add(WordEquation(text, term));
    }
  }

  String? unreadable;

  int _symbol(String name) {
    final index = symbols.indexOf(name);
    if (index >= 0) return index;
    symbols.add(name);
    return symbols.length - 1;
  }
}

String _normalized(String text) => text
    .replaceAll(RegExp('[–—−]'), '-')
    .replaceAll(RegExp('[×·⋅∙]'), '*')
    .replaceAll(RegExp('[÷:]'), '/')
    .replaceAll('==', '=');

final _operators = RegExp(r'[+\-*/=]');

/// Die Zeilen in [text]. Bei einem Gitter, also wenn zwischen den Zeilen welche
/// nur aus Rechenzeichen stehen, kommen die Gleichungen der Spalten dazu:
///
///     A + B = 7
///     *   -
///     C + D = 9
///     =   =
///     8   1
List<String> equationLines(String text) {
  final lines = [
    for (final line in text.split(RegExp(r'\r?\n')))
      if (line.trim().isNotEmpty) line,
  ];
  bool onlySigns(String line) =>
      RegExp(r'^[\s+\-*/=]+$').hasMatch(_normalized(line));
  if (lines.length < 3 || !lines.any(onlySigns)) return lines;

  final columns = <String>[];
  for (final line in lines) {
    final parts = onlySigns(line)
        ? _operators.allMatches(_normalized(line)).map((match) => match[0]!)
        : _normalized(line)
              .split(RegExp(r'[\s+\-*/=]+'))
              .where((word) => word.isNotEmpty);
    for (final (i, part) in parts.indexed) {
      if (i == columns.length) columns.add('');
      columns[i] = '${columns[i]} $part'.trim();
    }
  }
  return [
    for (final line in lines)
      if (!onlySigns(line) && line.contains('=')) line.trim(),
    // Rechts steht oft nur das Ergebnis der Zeilen.
    for (final column in columns)
      if (column.contains('=')) column,
  ];
}

/// Liest eine Gleichung: Punkt vor Strich, Klammern, Vorzeichen und `^` mit einer
/// festen Zahl.
final class _Reader {
  _Reader(this.owner, this.text, {required this.letters});

  final WordEquations owner;
  final String text;
  final bool letters;
  int _at = 0;

  static final _word = RegExp(r'[\p{L}\p{N}_]+', unicode: true),
      _digits = RegExp(r'^\d+$'),
      _digit = RegExp(r'\d');

  /// Der Unterschied beider Seiten oder `null` bei einem Schreibfehler. Ohne
  /// `=` soll null herauskommen.
  Term? read() {
    try {
      var term = _sum();
      if (_take('=')) term = OperationTerm('-', term, _sum());
      _skip();
      return _at == text.length ? term : null;
    } on FormatException {
      return null;
    }
  }

  void _skip() {
    while (_at < text.length && text[_at].trim().isEmpty) {
      _at++;
    }
  }

  bool _take(String sign) {
    _skip();
    if (!text.startsWith(sign, _at)) return false;
    _at++;
    return true;
  }

  Term _sum() {
    var term = _product();
    while (true) {
      if (_take('+')) {
        term = OperationTerm('+', term, _product());
      } else if (_take('-')) {
        term = OperationTerm('-', term, _product());
      } else {
        return term;
      }
    }
  }

  Term _product() {
    var term = _signed();
    while (true) {
      if (_take('*')) {
        term = OperationTerm('*', term, _signed());
      } else if (_take('/')) {
        term = OperationTerm('/', term, _signed());
      } else {
        return term;
      }
    }
  }

  Term _signed() {
    if (_take('+')) return _signed();
    if (_take('-')) return OperationTerm('-', const NumberTerm(0), _signed());
    final base = _single();
    if (!_take('^')) return base;
    _skip();
    final exponent = _digit.matchAsPrefix(text, _at);
    if (exponent == null) throw const FormatException();
    _at++;
    Term term = const NumberTerm(1);
    for (var i = 0; i < int.parse(exponent[0]!); i++) {
      term = i == 0 ? base : OperationTerm('*', term, base);
    }
    return term;
  }

  Term _single() {
    if (_take('(')) {
      final term = _sum();
      if (!_take(')')) throw const FormatException();
      return term;
    }
    _skip();
    final word = _word.matchAsPrefix(text, _at)?[0];
    if (word == null) throw const FormatException();
    _at += word.length;
    if (_digits.hasMatch(word)) {
      final value = int.tryParse(word);
      if (value == null || word.length > 15) throw const FormatException();
      if (value > owner.largest) owner.largest = value;
      return NumberTerm(value);
    }
    if (!letters) return NameTerm(owner._symbol(word));
    // Genauer rechnet auch der Browser nicht.
    if (word.length > 15) throw const FormatException();
    return DigitsTerm([
      for (final rune in word.runes)
        if (String.fromCharCode(rune) case final char)
          int.tryParse(char) == null ? owner._symbol(char) : ~int.parse(char),
    ]);
  }
}
