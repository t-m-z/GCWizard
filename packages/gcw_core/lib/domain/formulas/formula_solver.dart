/// Rechnet alle Formeln einer Gruppe aus (ADR-0016): setzt Werte und
/// Ergebnisse früherer Formeln ein und probiert Bereiche durch.
library;

import '../variables/variable_text.dart';
import '../../src/result.dart';
import 'formula.dart';
import 'formula_group.dart';
import 'formula_mask.dart';

/// Ein Ergebnis. [text] ist bei `ok == false` die Formel, soweit eingesetzt.
typedef FormulaResult = ({String text, bool ok, Map<String, int> values});

final class FormulaSolver {
  FormulaSolver(FormulaGroup group) : formulas = group.formulas {
    for (final (:name, :text, :range) in group.values) {
      final key = name.trim();
      // Ein Name nur aus Ziffern würde Zahlen ersetzen.
      if (text.trim().isEmpty || !_letters.hasMatch(key)) continue;
      if (_names.contains(key.toLowerCase())) continue;
      if (range) {
        final values = _range(text);
        if (values == null) continue;
        _ranges[key] = values;
      } else {
        _fixed[key] = _enclosed(text.replaceAll('\n', ' ').trim());
      }
      _names.add(key.toLowerCase());
    }
    final references = <String, int>{};
    for (final (i, formula) in formulas.indexed) {
      _parts.add(_split(formula.text.trim(), references));
      references.putIfAbsent('${i + 1}', () => i);
      if (formula.name.trim().isNotEmpty) {
        references.putIfAbsent(referenceKey(formula.name), () => i);
      }
    }
  }

  final List<Formula> formulas;

  final _names = <String>{};
  final _fixed = <String, String>{};
  final _ranges = <String, List<int>>{};

  /// Zeichenvorrat je Formel: fester Text und Teile zum Rechnen.
  final _parts = <List<_Part>>[];
  final _tokensOf = <String, List<FormulaToken>>{};
  final _solved = <String, FormulaResult>{};

  /// Namen aller Variablen, die einen brauchbaren Wert haben.
  Iterable<String> get names => _fixed.keys.followedBy(_ranges.keys);

  /// Die Bereiche, von denen das Ergebnis der Formel [index] abhängt.
  late final List<Variables> ranges = [
    for (var i = 0; i < formulas.length; i++)
      {
        for (final MapEntry(:key, :value) in _ranges.entries)
          if (_uses(i).contains(key)) key: value,
      },
  ];

  /// Rechnet die Formel [index] mit den [values] ihrer Bereiche aus.
  FormulaResult solve(int index, Map<String, int> values) {
    final used = {for (final name in ranges[index].keys) name: values[name]!};
    return _solved['$index ${used.values.join(' ')}'] ??= _solve(index, used);
  }

  FormulaResult _solve(int index, Map<String, int> values) {
    final parts = _parts[index];
    var ok = parts.any((part) => part.calculate);
    final result = StringBuffer();
    for (final part in parts) {
      final text = _Filling(this, values).fill(part);
      final value = !part.calculate
          ? text
          : text == null
          ? null
          : evaluateFormula(text);
      ok &= value != null;
      result.write(value ?? (part.brackets ? '[$text]' : text ?? part.source));
    }
    return (text: result.toString(), ok: ok, values: values);
  }

  /// Die Formel [index] mit allen festen Werten, aber ohne die Bereiche, für
  /// Tools, die Bereiche selbst durchprobieren. `null`, wenn sie dafür zu
  /// verschachtelt ist.
  String? withoutFixedValues(int index) {
    final result = StringBuffer();
    for (final part in _parts[index]) {
      final text = _Filling(this, null).fill(part);
      if (text == null) return null;
      result.write(part.brackets ? '[$text]' : text);
    }
    return result.toString();
  }

  late final _used = <int, Set<String>>{};

  Set<String> _uses(int index) => _used[index] ??= () {
    final found = <String>{}, seen = <String>{};
    void visit(List<FormulaToken> tokens, Map<String, int> references) {
      for (final (:text, :kind) in tokens) {
        if (kind == FormulaTokenKind.reference) {
          found.addAll(_uses(references[text]!));
        } else if (kind == FormulaTokenKind.variable && seen.add(text)) {
          if (_ranges.containsKey(text)) found.add(text);
          if (_fixed[text] case final value?) visit(_tokens(value), const {});
        }
      }
    }

    for (final part in _parts[index]) {
      visit(part.tokens, part.references);
    }
    return found;
  }();

  List<FormulaToken> _tokens(String value) =>
      _tokensOf[value] ??= formulaTokens(value, names);

  /// Mit eckigen Klammern wird nur darin gerechnet, sonst Zeile für Zeile.
  /// Verweise auf frühere Formeln gelten überall.
  List<_Part> _split(String text, Map<String, int> references) {
    final known = Map.of(references);
    _Part part(String source, {bool calculate = true, bool brackets = false}) =>
        (
          source: source,
          calculate: calculate,
          brackets: brackets,
          references: known,
          tokens: formulaTokens(
            source,
            calculate ? names : const [],
            references: known.keys.toSet(),
          ),
        );
    final groups = _brackets.allMatches(text).toList();
    if (groups.isEmpty) {
      return [
        for (final (i, line) in text.split('\n').indexed) ...[
          if (i > 0) part('\n', calculate: false),
          part(line, calculate: line.trim().isNotEmpty),
        ],
      ];
    }
    final parts = <_Part>[];
    var end = 0;
    for (final group in groups) {
      parts
        ..add(part(text.substring(end, group.start), calculate: false))
        ..add(part(group[1]!, brackets: true));
      end = group.end;
    }
    return parts..add(part(text.substring(end), calculate: false));
  }

  /// Ein Wert mit Rechenzeichen zählt als Ganzes: Mit A = 1+2 ist 2*A sechs.
  static String _enclosed(String value) {
    if (!_operator.hasMatch(normalizeFormulaOperators(value))) return value;
    return parseFormula(value) is FormulaText ? value : '($value)';
  }

  static List<int>? _range(String text) {
    if (text.contains(RegExp('[\n;=:]'))) return null;
    return switch (parseVariables(
      'x=${normalizeFormulaCharacters(text)}',
      '',
    )) {
      Ok(:final value) => value.values.first,
      Err() => null,
    };
  }

  static final _letters = RegExp(r'\p{L}', unicode: true);
  static final _operator = RegExp(r'[+\-*!^%/]');
  static final _brackets = RegExp(r'\[([^\]]+)\]');
}

typedef _Part = ({
  String source,
  bool calculate,
  bool brackets,
  Map<String, int> references,
  List<FormulaToken> tokens,
});

/// Setzt Werte und Verweise in einen Teil ein. Ohne [values] bleiben die Namen
/// der Bereiche stehen.
final class _Filling {
  _Filling(this.solver, this.values);

  final FormulaSolver solver;
  final Map<String, int>? values;

  /// Werte dürfen andere Werte nennen, auch im Kreis. Eine solche Variable
  /// bleibt beim zweiten Mal stehen.
  final _active = <String>{};
  int _steps = 0;

  /// So viele Stücke ergibt eine vernünftige Formel nie; Werte, die einander
  /// mehrfach nennen, wüchsen sonst ohne Ende.
  static const _maxSteps = 20000;

  String? fill(_Part part) {
    final result = StringBuffer();
    return _add(part.tokens, part.references, part.calculate, result)
        ? result.toString()
        : null;
  }

  bool _add(
    List<FormulaToken> tokens,
    Map<String, int> references,
    bool calculate,
    StringBuffer result,
  ) {
    for (final (:text, :kind) in tokens) {
      if (++_steps > _maxSteps) return false;
      switch (kind) {
        case FormulaTokenKind.reference:
          final other = _result(references[text]!, calculate);
          if (other == null) return false;
          result.write(other);
        case FormulaTokenKind.variable:
          if (solver._ranges.containsKey(text)) {
            result.write(values?[text] ?? text);
          } else if (_active.add(text)) {
            final inner = solver._tokens(solver._fixed[text]!);
            if (!_add(inner, const {}, calculate, result)) return false;
            _active.remove(text);
          } else {
            result.write(text);
          }
        default:
          result.write(text);
      }
    }
    return true;
  }

  String? _result(int index, bool calculate) {
    final values = this.values;
    if (values == null && solver.ranges[index].isNotEmpty) {
      final parts = solver._parts[index].where((part) => part.source != '');
      if (parts.length != 1 || !parts.single.calculate) return null;
      final inner = _Filling(solver, null).fill(parts.single);
      return inner == null ? null : '($inner)';
    }
    final (:text, :ok, values: _) = solver.solve(index, values ?? const {});
    final plain = text.replaceAll('\n', ' ');
    if (!ok) {
      final open = plain.startsWith('[') && plain.endsWith(']');
      return '(${open ? plain.substring(1, plain.length - 1) : plain})';
    }
    // Wie bei Werten: {1}^2 mit -5 ist 25.
    return calculate && plain.startsWith('-') ? '($plain)' : plain;
  }
}

/// Art eines Stücks für die Anzeige.
enum FormulaSpanKind { text, number, operator, name, variable, error }

/// Zerlegt [text] für die farbige Anzeige. Unbekannte Buchstaben und Klammern
/// ohne Gegenstück sind Fehler.
List<({String text, FormulaSpanKind kind})> formulaSpans(
  String text,
  Iterable<String> names, {
  Set<String> references = const {},
}) {
  final spans = <({String text, FormulaSpanKind kind})>[];
  void add(String text, FormulaSpanKind kind) {
    if (text.isEmpty) return;
    if (spans.lastOrNull case final last? when last.kind == kind) {
      spans.last = (text: last.text + text, kind: kind);
    } else {
      spans.add((text: text, kind: kind));
    }
  }

  /// Einzelne Zeichen; `position` zählt im ganzen Teil.
  void addPlain(String text, int position, Set<int> unmatched) {
    var index = 0;
    for (final match in _plain.allMatches(text)) {
      add(text.substring(index, match.start), FormulaSpanKind.text);
      add(
        match[0]!,
        match[4] != null
            ? FormulaSpanKind.name
            : unmatched.contains(position + match.start) || match[3] != null
            ? FormulaSpanKind.error
            : match[1] != null
            ? FormulaSpanKind.number
            : FormulaSpanKind.operator,
      );
      index = match.end;
    }
    add(text.substring(index), FormulaSpanKind.text);
  }

  void addFormula(String formula) {
    final tokens = formulaTokens(formula, names, references: references);
    // Die Schreibweise des Nutzers steht nicht im Token, wohl aber die Länge.
    final starts = <int>[];
    var position = 0;
    for (final (:text, :kind) in tokens) {
      starts.add(position);
      position += kind == FormulaTokenKind.reference
          ? formula.indexOf('}', position) + 1 - position
          : text.length;
    }
    final unmatched = _unmatched(formula, tokens, starts);
    for (var i = 0; i < tokens.length; i++) {
      final kind = tokens[i].kind;
      final start = starts[i];
      // Einfacher Text kommt Zeichen für Zeichen, Zahlen brauchen alles.
      while (kind == FormulaTokenKind.text &&
          i + 1 < tokens.length &&
          tokens[i + 1].kind == kind) {
        i++;
      }
      final end = i + 1 < starts.length ? starts[i + 1] : formula.length;
      final source = formula.substring(start, end);
      switch (kind) {
        case FormulaTokenKind.text:
          addPlain(source, start, unmatched);
        case FormulaTokenKind.string:
          add(source, FormulaSpanKind.text);
        case FormulaTokenKind.function || FormulaTokenKind.constant:
          add(source, FormulaSpanKind.name);
        case FormulaTokenKind.variable || FormulaTokenKind.reference:
          add(source, FormulaSpanKind.variable);
      }
    }
  }

  final groups = FormulaSolver._brackets.allMatches(text).toList();
  if (groups.isEmpty) {
    addFormula(text);
    return spans;
  }
  var end = 0;
  void addFixed(String text) {
    for (final (text: text, :kind) in formulaTokens(
      text,
      const [],
      references: references,
    )) {
      kind == FormulaTokenKind.reference
          ? add('{$text}', FormulaSpanKind.variable)
          : add(text, FormulaSpanKind.text);
    }
  }

  for (final group in groups) {
    addFixed(text.substring(end, group.start));
    add('[', FormulaSpanKind.operator);
    addFormula(group[1]!);
    add(']', FormulaSpanKind.operator);
    end = group.end;
  }
  addFixed(text.substring(end));
  return spans;
}

/// Stellen der Klammern ohne Gegenstück.
Set<int> _unmatched(
  String formula,
  List<FormulaToken> tokens,
  List<int> starts,
) {
  final open = <int>[], wrong = <int>{};
  for (final (i, (:text, :kind)) in tokens.indexed) {
    if (kind != FormulaTokenKind.text) continue;
    for (var j = 0; j < text.length; j++) {
      final close = const {'(': ')', '{': '}'}[text[j]];
      if (close != null) {
        open.add(starts[i] + j);
      } else if (text[j] == ')' || text[j] == '}') {
        final start = open.lastOrNull;
        if (start != null &&
            const {'(': ')', '{': '}'}[formula[start]] == text[j]) {
          open.removeLast();
        } else {
          wrong.add(starts[i] + j);
        }
      }
    }
  }
  return wrong..addAll(open);
}

final _plain = RegExp(
  r'(\d+(?:\.\d+)?)|([^\p{L}\d\s])|((?!e\s*\^)\p{L})|(e)',
  unicode: true,
);
