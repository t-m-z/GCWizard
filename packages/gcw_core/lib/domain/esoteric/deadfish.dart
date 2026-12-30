/// Deadfish: vier Befehle, ein Wert.
library;

import '../../src/result.dart';

/// Alle ausgegebenen Werte. [commands] sind die Zeichen für plus eins, minus
/// eins, quadrieren und ausgeben.
Result<List<int>> runDeadfish(String input, String commands) {
  final values = <int>[];
  var value = 0;
  for (final sign in input.toLowerCase().split('')) {
    switch (commands.indexOf(sign)) {
      case 0:
        value++;
      case 1:
        value--;
      case 2:
        // Größeres kann der Browser nicht genau rechnen.
        if (value > 90000000) {
          return const Err(
            AppException('error_deadfish_large', fields: {'field': 'input'}),
          );
        }
        value *= value;
      case 3:
        values.add(value);
    }
    // So steht es in der Beschreibung: Nur genau diese Werte werden null.
    if (value == 256 || value == -1) value = 0;
  }
  return Ok(values);
}
