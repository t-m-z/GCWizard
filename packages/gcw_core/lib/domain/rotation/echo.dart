/// Echo-Chiffre: Spiegelung im Kreis.
library;

import '../../src/result.dart';

/// [key] ist das Alphabet auf dem Kreis, mit ungerader Länge.
Result<String> echoCipher(String input, String key, {required bool decrypt}) {
  if (input.length < 2) return _error('error_echo_short', 'input');
  if (key.length.isEven) return _error('error_echo_even', 'key');
  final output = StringBuffer(input[0]);
  var last = key.indexOf(input[0]);
  if (last < 0) return _error('error_echo_character', 'input');
  for (final char in input.split('').skip(1)) {
    final position = key.indexOf(char);
    if (position < 0) return _error('error_echo_character', 'input');
    // Verschlüsseln: p = 2 k - l. Entschlüsseln: k = (p + l) / 2; bei
    // ungerader Länge n teilt (n + 1) / 2 durch zwei.
    final next = decrypt
        ? (position + last) * ((key.length + 1) ~/ 2) % key.length
        : (2 * position - last) % key.length;
    output.write(key[next]);
    last = decrypt ? next : position;
  }
  return Ok('$output');
}

Err<String> _error(String code, String field) =>
    Err(AppException(code, fields: {'field': field}));
