/// Texte, in denen Formeln mit Variablen stehen (ADR-0016), zum Beispiel
/// `N 52° [A].[B*2]`.
library;

import 'formula.dart';

/// Mit eckigen Klammern gelten Variablen und Rechnungen nur darin, sonst im
/// ganzen Text. Groß und klein ist bei den Namen der Variablen egal.
final class FormulaMask {
  FormulaMask(String text, Iterable<String> variables) {
    final names = variables.toList()..sort((a, b) => b.length - a.length);
    final groups = _group.allMatches(text).toList();
    if (groups.isEmpty) {
      _parts.add((text: text, group: _tokens(text, names)));
      return;
    }
    var end = 0;
    for (final group in groups) {
      _parts.add((text: text.substring(end, group.start), group: null));
      _parts.add((text: group[0]!, group: _tokens(group[1]!, names)));
      end = group.end;
    }
    _parts.add((text: text.substring(end), group: null));
  }

  static final _group = RegExp(r'\[(.+?)\]');

  final List<({String text, List<_Token>? group})> _parts = [];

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
          token.variable ? '${values[token.text]}' : token.text,
      ].join();
      final value = evaluateFormula(formula);
      result.write(value ?? (_parts.length == 1 ? formula : '[$formula]'));
    }
    return result.toString();
  }
}

typedef _Token = ({String text, bool variable});

final _letter = RegExp(r'\p{L}', unicode: true);
final _word = RegExp(r'[\p{L}\p{N}_]', unicode: true);
final _function = RegExp(
  '(${formulaFunctions.join('|')})(?=\\s*\\()',
  caseSensitive: false,
);
final _constant = RegExp(
  '(${(formulaConstants.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})',
  caseSensitive: false,
);

/// Zerlegt eine Formel in Variablen und festen Text. Fest bleiben Texte in
/// Anführungszeichen, Funktionen und Konstanten: Das `i` in `sin(…)` ist keine
/// Variable.
List<_Token> _tokens(String formula, List<String> names) {
  final tokens = <_Token>[];
  final plain = normalizeFormulaCharacters(formula);
  final patterns = [
    for (final name in names)
      (name: name, pattern: RegExp(RegExp.escape(name), caseSensitive: false)),
  ];
  var index = 0;
  var afterString = false;
  var afterLetter = false;
  void add(int end) {
    tokens.add((text: formula.substring(index, end), variable: false));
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
        add(end + 1);
        afterString = true;
        continue;
      }
    }
    if (character != ' ') afterString = false;
    if (!afterLetter) {
      if (_function.matchAsPrefix(plain, index) case final match?) {
        add(match.end);
        continue;
      }
      final match = _constant.matchAsPrefix(plain, index);
      final free = index == 0 || !_letter.hasMatch(plain[index - 1]);
      if (match != null &&
          free &&
          (match.end == plain.length || !_word.hasMatch(plain[match.end]))) {
        add(match.end);
        continue;
      }
    }
    final variable = patterns
        .where((p) => p.pattern.matchAsPrefix(formula, index) != null)
        .firstOrNull;
    if (variable != null) {
      tokens.add((text: variable.name, variable: true));
      index += variable.name.length;
      afterLetter = false;
      continue;
    }
    afterLetter = _letter.hasMatch(character);
    add(index + 1);
  }
  return tokens;
}
