/// Beziehungen zwischen zwei Elementen als Text und als Datei der alten App.
library;

import 'dart:convert';

const maxCategories = 10, maxItems = 15;

/// Ein Element: Kategorie und Nummer, beide ab 0.
typedef Item = ({int category, int item});

/// [first] gehört zu [second] oder ausdrücklich nicht.
typedef Relation = ({Item first, Item second, bool together});

/// `A1` für das erste Element der ersten Kategorie.
String codeOf(Item item) =>
    '${String.fromCharCode(65 + item.category)}${item.item + 1}';

String relationText(Relation relation) =>
    '${codeOf(relation.first)}${relation.together ? '+' : '-'}'
    '${codeOf(relation.second)}';

String relationsText(Iterable<Relation> relations) =>
    relations.map(relationText).join(', ');

final _relation = RegExp(r'^([A-Z])(\d{1,2})([+\-])([A-Z])(\d{1,2})$');

/// Liest `A1+B2, A3-C1`. Was keine Beziehung ist, steht in `unknown`.
({List<Relation> relations, List<String> unknown}) readRelations(String text) {
  final relations = <Relation>[], unknown = <String>[];
  final parts = text
      .toUpperCase()
      .replaceAll(RegExp('[−–]'), '-')
      .replaceAllMapped(RegExp(r'\s*([+\-])\s*'), (match) => match[1]!)
      .split(RegExp(r'[\s,;]+'));
  for (final part in parts) {
    if (part.isEmpty) continue;
    final match = _relation.firstMatch(part);
    final relation = match == null
        ? null
        : _between(
            (_letter(match[1]!), int.parse(match[2]!) - 1),
            (_letter(match[4]!), int.parse(match[5]!) - 1),
            together: match[3] == '+',
          );
    relation == null ? unknown.add(part) : relations.add(relation);
  }
  return (relations: relations, unknown: unknown);
}

int _letter(String letter) => letter.toUpperCase().codeUnitAt(0) - 65;

/// Die kleinere Kategorie steht vorn. `null` innerhalb einer Kategorie.
Relation? _between((int, int) p, (int, int) q, {required bool together}) {
  if (p.$1 == q.$1 || p.$2 < 0 || q.$2 < 0) return null;
  final (first, second) = p.$1 < q.$1 ? (p, q) : (q, p);
  return (
    first: (category: first.$1, item: first.$2),
    second: (category: second.$1, item: second.$2),
    together: together,
  );
}

/// Inhalt einer gespeicherten Datei.
typedef SavedPuzzle = ({
  int categories,
  int items,
  List<List<String>> names,
  List<Relation> relations,
});

/// In der Datei beginnen die Nummern bei 0 und `b0a1` heißt B1 mit A2.
final _saved = RegExp(r'^([a-zA-Z])(\d+)([a-zA-Z])(\d+)$');

/// `null`, wenn es keine solche Datei ist oder das Rätsel zu groß wäre.
SavedPuzzle? readSaved(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (json is! Map) return null;
  final categories = int.tryParse('${json['nc']}');
  final items = int.tryParse('${json['ni']}');
  if (categories == null ||
      items == null ||
      categories < 2 ||
      categories > maxCategories ||
      items < 2 ||
      items > maxItems) {
    return null;
  }
  final relations = <Relation>[];
  for (final (key, together) in [('p', true), ('n', false)]) {
    final entries = json[key] ?? const <Object?>[];
    if (entries is! List) return null;
    for (final entry in entries) {
      final match = _saved.firstMatch('$entry');
      final relation = match == null
          ? null
          : _between(
              (_letter(match[1]!), int.parse(match[2]!)),
              (_letter(match[3]!), int.parse(match[4]!)),
              together: together,
            );
      if (relation == null) return null;
      relations.add(relation);
    }
  }
  final names = json['items'] ?? const <Object?>[];
  if (names is! List) return null;
  return (
    categories: categories,
    items: items,
    names: [
      for (final row in names)
        [
          if (row is List)
            for (final name in row) '${name ?? ''}',
        ],
    ],
    relations: relations,
  );
}

String writeSaved(SavedPuzzle puzzle) {
  String code(Item item) => '${codeOf(item)[0].toLowerCase()}${item.item}';
  List<String> entries(bool together) => [
    for (final (:first, :second, together: own) in puzzle.relations)
      if (own == together)
        // Die alte App liest zuerst die Zeile ihres Rasters.
        first.category == 0
            ? '${code(second)}${code(first)}'
            : '${code(first)}${code(second)}',
  ];
  return jsonEncode({
    'items': puzzle.names,
    'n': entries(false),
    'nc': puzzle.categories,
    'ni': puzzle.items,
    'p': entries(true),
  });
}
