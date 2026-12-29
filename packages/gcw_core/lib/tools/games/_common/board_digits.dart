/// Zeichen für Bretter mit Ziffern.
library;

import '../../../src/result.dart';

const boardDigits = ['1', '2', '3', '4', '5', '6', '7', '8', '9'];

/// Die Ziffern, wenn auf dem Brett nichts anderes steht.
Result<List<String>> onlyDigits(Set<String> used) {
  final other = used.where((sign) => !boardDigits.contains(sign)).firstOrNull;
  return other == null
      ? const Ok(boardDigits)
      : Err(
          AppException(
            'error_board_digit',
            fields: {'field': 'board', 'sign': other},
          ),
        );
}
