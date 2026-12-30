/// Texte, in denen Formeln mit Variablen stehen (ADR-0016), zum Beispiel
/// `N 52° [A].[B*2]`.
library;

import 'formula.dart';

/// Mit eckigen Klammern gelten Variablen und Rechnungen nur darin, sonst im
/// ganzen Text. Groß und klein ist bei den Namen der Variablen egal.
final class FormulaMask {
  FormulaMask(String text, Iterable<String> names) {
    final groups = _group.allMatches(text).toList();
    if (groups.isEmpty) {
      _parts.add((text: text, group: formulaTokens(text, names)));
      return;
    }
    var end = 0;
    for (final group in groups) {
      _parts.add((text: text.substring(end, group.start), group: null));
      _parts.add((text: group[0]!, group: formulaTokens(group[1]!, names)));
      end = group.end;
    }
    _parts.add((text: text.substring(end), group: null));
  }

  static final _group = RegExp(r'\[(.+?)\]');

  final List<({String text, List<FormulaToken>? group})> _parts = [];

  /// Der Text mit eingesetzten [values] und ausgerechneten Formeln. Was sich
  /// nicht berechnen lässt, bleibt mit den eingesetzten Werten stehen.
  String fill(Map<String, int> values) {
    final result = StringBuffer();
    for (final (:text, :group) in _parts) {
      if (group == null) {
        result.write(text);
        continue;
      }
      final formula = [
        for (final token in group)
          token.kind == FormulaTokenKind.variable
              ? '${values[token.text]}'
              : token.text,
      ].join();
      final value = evaluateFormula(formula);
      result.write(value ?? (_parts.length == 1 ? formula : '[$formula]'));
    }
    return result.toString();
  }
}

/// Was ein Stück einer Formel ist.
enum FormulaTokenKind {
  /// Zahlen, Rechenzeichen, Klammern und alles Unbekannte.
  text,
  string,
  function,
  constant,
  variable,

  /// `{1}` oder `{Name}` für das Ergebnis einer anderen Formel.
  reference,
}

/// Bei [FormulaTokenKind.variable] steht in `text` der Name aus der Liste,
/// nicht die Schreibweise in der Formel.
typedef FormulaToken = ({String text, FormulaTokenKind kind});

final _letter = RegExp(r'\p{L}', unicode: true);
final _reference = RegExp(r'\{([^{}]*)\}');
final _word = RegExp(r'[\p{L}\p{N}_]', unicode: true);
final _function = RegExp(
  '(${formulaFunctions.join('|')})(?=\\s*\\()',
  caseSensitive: false,
);
final _constant = RegExp(
  '(${(formulaConstants.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})',
  caseSensitive: false,
);

/// Die Schreibweise eines Verweises zum Vergleichen: ohne Leerraum, klein.
String referenceKey(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'\s'), '');

/// Zerlegt eine Formel in Variablen und festen Text. Fest bleiben Texte in
/// Anführungszeichen, Funktionen und Konstanten: Das `i` in `sin(…)` ist keine
/// Variable. Mit [references] werden `{…}` mit einem dieser Schlüssel zu
/// Verweisen, siehe [referenceKey].
List<FormulaToken> formulaTokens(
  String formula,
  Iterable<String> names, {
  Set<String> references = const {},
}) {
  final tokens = <FormulaToken>[];
  final plain = normalizeFormulaCharacters(formula);
  final patterns = [
    for (final name in names.toList()..sort((a, b) => b.length - a.length))
      (name: name, pattern: RegExp(RegExp.escape(name), caseSensitive: false)),
  ];
  var index = 0;
  var afterString = false;
  var afterLetter = false;
  void add(int end, [FormulaTokenKind kind = FormulaTokenKind.text]) {
    tokens.add((text: formula.substring(index, end), kind: kind));
    index = end;
  }

  while (index < formula.length) {
    final character = plain[index];
    if (character == '"' || character == "'") {
      // Hinter einer Zahl ist das Zeichen eine Einheit: 23.456'.
      final before = plain.substring(0, index).trimRight();
      final unit =
          before.isNotEmpty &&
          RegExp('[^(,]').hasMatch(before[before.length - 1]);
      final end = plain.indexOf(character, index + 1);
      if (end > 0 && (afterString || !unit)) {
        add(end + 1, FormulaTokenKind.string);
        afterString = true;
        continue;
      }
    }
    if (character != ' ') afterString = false;
    if (_reference.matchAsPrefix(formula, index) case final match?
        when references.contains(referenceKey(match[1]!))) {
      tokens.add((
        text: referenceKey(match[1]!),
        kind: FormulaTokenKind.reference,
      ));
      index = match.end;
      afterLetter = false;
      continue;
    }
    if (!afterLetter) {
      if (_function.matchAsPrefix(plain, index) case final match?) {
        add(match.end, FormulaTokenKind.function);
        continue;
      }
      final match = _constant.matchAsPrefix(plain, index);
      final free = index == 0 || !_letter.hasMatch(plain[index - 1]);
      if (match != null &&
          free &&
          (match.end == plain.length || !_word.hasMatch(plain[match.end]))) {
        add(match.end, FormulaTokenKind.constant);
        continue;
      }
    }
    final variable = patterns
        .where((p) => p.pattern.matchAsPrefix(formula, index) != null)
        .firstOrNull;
    if (variable != null) {
      tokens.add((text: variable.name, kind: FormulaTokenKind.variable));
      index += variable.name.length;
      afterLetter = false;
      continue;
    }
    afterLetter = _letter.hasMatch(character);
    add(index + 1);
  }
  return tokens;
}
