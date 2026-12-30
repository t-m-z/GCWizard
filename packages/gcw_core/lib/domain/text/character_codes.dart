/// Zeichen und ihre Nummern (ASCII, Unicode).
library;

import 'dart:convert';
import 'dart:math';

/// Zahlen aus der Eingabe, bei fester Länge ohne Rücksicht auf Trennzeichen.
/// Zu große Zahlen fallen weg.
List<int> characterCodes(String input, {int base = 10, int digits = 0}) {
  final digit = switch (base) {
    2 => '[01]',
    16 => '[0-9A-Fa-f]',
    _ => '[0-9]',
  };
  final groups = [
    for (final match in RegExp('$digit+').allMatches(input)) match[0]!,
  ];
  final all = groups.join();
  return [
    for (final group
        in digits == 0
            ? groups
            : [
                for (var i = 0; i < all.length; i += digits)
                  all.substring(i, min(i + digits, all.length)),
              ])
      if (int.tryParse(group, radix: base) case final value?
          when value <= 0x10FFFF)
        value,
  ];
}

/// Bytes, die UTF-8 ergeben, sonst Zeichennummern.
String textOfCharacterCodes(List<int> values) {
  if (values.every((value) => value <= 0xFF)) {
    try {
      return utf8.decode(values);
    } on FormatException {
      // Dann sind es Zeichennummern wie 228 für ä.
    }
  }
  return String.fromCharCodes(values);
}
