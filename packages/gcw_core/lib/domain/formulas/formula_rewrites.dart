/// Umschreibungen, mit denen Formeln aus Listings rechenbar werden.
library;

import 'formula_mask.dart';

/// Eine Umschreibung und ihre Beschriftung, in jeder Sprache gleich.
typedef FormulaRewrite = ({String label, String Function(String text) apply});

/// Alle Umschreibungen in der Reihenfolge, in der sie zusammen gelten.
final List<FormulaRewrite> formulaRewrites = [
  (label: '( ) → [ ]', apply: (text) => _outerBrackets(text, '(', ')')),
  (label: '{ } → [ ]', apply: (text) => _outerBrackets(text, '{', '}')),
  (label: 'x → *', apply: _multiplication),
];

/// Macht die äußeren Klammern eckig. Eckige zählen mit, damit in ihnen nichts
/// ersetzt wird. Die Klammer einer Funktion wie `max(…)` bleibt rund.
String _outerBrackets(String text, String open, String close) {
  final result = StringBuffer();
  // Je offener Klammer: Wird ihr Ende eckig?
  final square = <bool>[];
  var afterFunction = false;
  for (final (text: part, :kind) in formulaTokens(text, const [])) {
    if (part == open || part == '[') {
      square.add(square.isEmpty && !afterFunction);
      result.write(square.last ? '[' : part);
    } else if ((part == close || part == ']') && square.isNotEmpty) {
      result.write(square.removeLast() ? ']' : part);
    } else {
      result.write(part);
    }
    if (part.trim().isNotEmpty) {
      afterFunction = kind == FormulaTokenKind.function;
    }
  }
  return result.toString();
}

/// Macht aus `x` ein Malzeichen, außer in `max(…)` und in Texten in
/// Anführungszeichen.
String _multiplication(String text) => [
  for (final (text: part, :kind) in formulaTokens(text, const []))
    kind == FormulaTokenKind.text && part.toLowerCase() == 'x' ? '*' : part,
].join();
