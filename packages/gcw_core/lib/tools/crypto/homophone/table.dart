/// Homophon: welche Zahlen für welchen Buchstaben stehen.
library;

import '../../../src/result.dart';
import 'frequencies.dart';
import 'model.dart';

/// Buchstabe → seine Zahlen. Keine Zahl steht für zwei Buchstaben.
Result<Map<String, List<int>>> homophoneTable(HomophoneModel model) {
  final Map<String, List<int>> table;
  switch (model.keyType) {
    case 'map':
      final own = _ownTable(model.key);
      if (own == null) return _error('error_homophone_table');
      table = own;
    case 'list':
      final numbers = _numbers(model.key);
      if (numbers.length != 100) {
        return _error('error_homophone_count', {'count': numbers.length});
      }
      table = _distribute(numbers, model.alphabet);
    default:
      if (model.multiplier.gcd(100) != 1) {
        return const Err(
          AppException(
            'error_homophone_multiplier',
            fields: {'field': 'multiplier'},
          ),
        );
      }
      table = _distribute([
        for (var i = 0; i < 100; i++)
          (model.rotation + i) * model.multiplier % 100,
      ], model.alphabet);
  }
  final seen = <int>{};
  for (final number in table.values.expand((numbers) => numbers)) {
    if (!seen.add(number)) {
      return _error('error_homophone_duplicate', {'number': number});
    }
  }
  return Ok(table);
}

Err<Map<String, List<int>>> _error(
  String code, [
  Map<String, Object?> fields = const {},
]) => Err(AppException(code, fields: {'field': 'key', ...fields}));

/// Höchstens neun Ziffern: mehr ist keine sinnvolle Zahl.
List<int> _numbers(String text) => [
  for (final match in RegExp(r'\d{1,9}').allMatches(text)) int.parse(match[0]!),
];

Map<String, List<int>> _distribute(List<int> numbers, String alphabet) {
  var next = 0;
  return {
    for (final MapEntry(key: letter, value: count)
        in letterFrequencies[alphabet]!.entries)
      letter: numbers.sublist(next, next += count),
  };
}

/// Eine Zeile je Zeichen, auch durch Semikolon getrennt.
Map<String, List<int>>? _ownTable(String text) {
  final table = <String, List<int>>{};
  for (final line in text.split(RegExp(r'[\n;]'))) {
    if (line.trim().isEmpty) continue;
    final match = RegExp(r'^\s*(\S)\s*[=:]([\d\s,]*)$').firstMatch(line);
    final numbers = _numbers(match?[2] ?? '');
    if (match == null || numbers.isEmpty) return null;
    table.putIfAbsent(match[1]!.toUpperCase(), () => []).addAll(numbers);
  }
  return table.isEmpty ? null : table;
}
