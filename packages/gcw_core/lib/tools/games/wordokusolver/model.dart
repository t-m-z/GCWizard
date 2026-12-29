/// Wordoku-Löser: geprüfte Eingabe.
library;

import '../../../src/result.dart';

typedef WordokuModel = ({String board, String letters, int number});

/// Neun Zeichen: die auf dem Brett, dann die übrigen aus [letters], notfalls
/// Ziffern.
Result<List<String>> wordokuSymbols(String letters, Set<String> used) {
  if (used.length > 9) {
    return Err(
      AppException(
        'error_wordokusolver_letters',
        fields: {'field': 'board', 'letters': used.join()},
      ),
    );
  }
  final symbols = {
    ...used,
    ...letters
        .toUpperCase()
        .replaceAll(RegExp(r'[\s.0_*|+\-]'), '')
        .runes
        .map(String.fromCharCode),
    for (var digit = 1; digit <= 9; digit++) '$digit',
  };
  return Ok(symbols.take(9).toList());
}
