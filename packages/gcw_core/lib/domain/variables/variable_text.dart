/// Texte mit Variablen, für die alle Werte durchprobiert werden (ARC-027).
///
/// `N52 23.[A][B]` mit `A = 1-3` und `B = 2,4` ergibt sechs Texte. Mit eckigen
/// Klammern gelten die Variablen nur darin, sonst im ganzen Text.
library;

import '../../src/result.dart';

/// Werte einer Variablen, aufsteigend und ohne Doppelte.
typedef Variables = Map<String, List<int>>;

/// So viele Werte darf eine einzelne Variable haben.
const _maxValues = 1000000;

/// Liest Zeilen wie `A = 1-3, 7, 10-20#2` aus dem Feld [field]; `#2` heißt jeder
/// zweite Wert.
Result<Variables> parseVariables(String text, String field) {
  final result = <String, List<int>>{};
  for (final line in text.split(RegExp(r'[\n;]'))) {
    if (line.trim().isEmpty) continue;
    AppException error(String code) =>
        AppException(code, fields: {'field': field, 'line': line.trim()});
    final match = RegExp(r'^\s*([^\s=:]+)\s*[=:]\s*([\d\s,#-]+)$')
        .firstMatch(line);
    if (match == null) return Err(error('error_variables_syntax'));
    final values = <int>{};
    for (final part in match[2]!.split(',')) {
      final range = RegExp(
        r'^\s*(\d{1,15})\s*(?:-\s*(\d{1,15})\s*(?:#\s*(\d{1,15})\s*)?)?$',
      ).firstMatch(part);
      if (range == null) return Err(error('error_variables_syntax'));
      final start = int.parse(range[1]!);
      final end = int.parse(range[2] ?? range[1]!);
      final step = int.parse(range[3] ?? '1');
      if (step == 0) return Err(error('error_variables_syntax'));
      if ((end - start).abs() ~/ step >= _maxValues) {
        return Err(error('error_variables_many'));
      }
      for (var i = 0; i <= (end - start).abs(); i += step) {
        values.add(start < end ? start + i : start - i);
      }
    }
    final name = match[1]!.toUpperCase();
    if (result.containsKey(name)) return Err(error('error_variables_twice'));
    result[name] = values.toList()..sort();
  }
  return Ok(result);
}

/// Anzahl der Kombinationen.
BigInt countCombinations(Variables variables) => variables.values.fold(
  BigInt.one,
  (product, values) => product * BigInt.from(values.length),
);

/// Alle Texte aus [mask]; die letzte Variable zählt am schnellsten. Groß und
/// klein ist bei den Namen der Variablen egal. Klammern fallen weg.
Iterable<String> expandVariables(String mask, Variables variables) sync* {
  final parts = _split(mask, variables.keys);
  for (final values in assignments(variables)) {
    yield [
      for (final (:text, :variable) in parts)
        variable == null ? text : values[variable],
    ].join();
  }
}

/// Alle Belegungen der Variablen; die letzte zählt am schnellsten.
Iterable<Map<String, int>> assignments(Variables variables) sync* {
  final names = variables.keys.toList();
  final indexes = [for (final _ in names) 0];
  while (true) {
    yield {
      for (final (i, name) in names.indexed) name: variables[name]![indexes[i]],
    };
    var i = names.length - 1;
    while (i >= 0 && indexes[i] == variables[names[i]]!.length - 1) {
      indexes[i--] = 0;
    }
    if (i < 0) return;
    indexes[i]++;
  }
}

typedef _Part = ({String text, String? variable});

List<_Part> _split(String mask, Iterable<String> names) {
  final parts = <_Part>[];
  void addText(String text) {
    if (text.isNotEmpty) parts.add((text: text, variable: null));
  }

  // Lange Namen zuerst, damit „AB“ nicht als „A“ und „B“ gilt.
  final sorted = names.toList()..sort((a, b) => b.length - a.length);
  final pattern = sorted.isEmpty
      ? null
      : RegExp(sorted.map(RegExp.escape).join('|'), caseSensitive: false);
  void addWithVariables(String text) {
    var end = 0;
    for (final match in pattern?.allMatches(text) ?? const <RegExpMatch>[]) {
      addText(text.substring(end, match.start));
      parts.add((text: '', variable: match[0]!.toUpperCase()));
      end = match.end;
    }
    addText(text.substring(end));
  }

  final groups = RegExp(r'\[(.+?)\]').allMatches(mask);
  if (groups.isEmpty) {
    addWithVariables(mask);
    return parts;
  }
  var end = 0;
  for (final group in groups) {
    addText(mask.substring(end, group.start));
    addWithVariables(group[1]!);
    end = group.end;
  }
  addText(mask.substring(end));
  return parts;
}
