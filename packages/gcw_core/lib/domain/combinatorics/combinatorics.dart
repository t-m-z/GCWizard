/// Anordnungen und Auswahlen von Zeichen (ARC-027).
library;

import '../../src/result.dart';

/// Die Zeichen von [text], höchstens [max].
Result<List<String>> combinatoricsCharacters(String text, {required int max}) {
  final characters = [for (final rune in text.runes) String.fromCharCode(rune)];
  if (characters.isNotEmpty && characters.length <= max) return Ok(characters);
  return Err(
    AppException(
      'error_combinatorics_length',
      fields: {'field': 'input', 'max': max},
    ),
  );
}

/// Alle Anordnungen von [characters], alphabetisch. Ohne [duplicates] steht
/// jede nur einmal da, auch wenn ein Zeichen mehrfach vorkommt.
List<String> permutations(List<String> characters, {required bool duplicates}) {
  // Jedes Zeichen an jede Stelle der bisherigen Anordnungen setzen.
  var lists = [<String>[]];
  for (final character in characters) {
    lists = [
      for (final list in lists)
        for (var i = 0; i <= list.length; i++)
          [...list.take(i), character, ...list.skip(i)],
    ];
  }
  final arrangements = lists.map((list) => list.join());
  return (duplicates ? arrangements : arrangements.toSet()).toList()
    ..sort(_compare);
}

/// Alle Auswahlen von [characters], die kürzesten zuerst. Die Zeichen bleiben
/// in ihrer Reihenfolge.
List<List<String>> combinations(List<String> characters) {
  final all = [
    for (var mask = 1; mask < 1 << characters.length; mask++)
      [
        for (final (i, character) in characters.indexed)
          if (mask & (1 << i) != 0) character,
      ],
  ];
  return all..sort((a, b) {
    final byLength = a.length.compareTo(b.length);
    return byLength != 0 ? byLength : _compare(a.join(), b.join());
  });
}

int _compare(String a, String b) {
  final byLetter = a.toLowerCase().compareTo(b.toLowerCase());
  return byLetter != 0 ? byLetter : a.compareTo(b);
}
