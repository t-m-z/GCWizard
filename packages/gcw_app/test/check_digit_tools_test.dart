// Rauchtest der Prüfziffern-Tools: Seite öffnen, rechnen, Ergebnis und Fehler
// sehen. Die Fälle der Logik stehen in `gcw_core/test/check_digits_test.dart`.
import 'package:flutter_test/flutter_test.dart';
import 'package:gcw_core/gcw_core.dart';

import 'support/pump.dart';

void main() {
  for (final (id, values, expected) in const [
    (
      'checkdigits_checknumber',
      {'member': 'isbn', 'number': '3-446-19313-8'},
      ['Number is correct', '3446193138', '44619313'],
    ),
    (
      'checkdigits_checknumber',
      {'member': 'ean', 'number': '96385073'},
      ['Number is not correct', '96385074'],
    ),
    (
      'checkdigits_calculate_digit',
      {'member': 'iban', 'number': 'NO86011117947'},
      ['NO93 8601 1117 947'],
    ),
    (
      'checkdigits_calculate_number',
      {'member': 'isbn', 'number': '344619313?'},
      ['3446193138'],
    ),
    (
      'checkdigits_calculate_digit',
      {'member': 'ean', 'number': '9638'},
      [
        'Wrong length. Expected number of characters including the check '
            'digit: 8, 13, 14, 18',
      ],
    ),
  ]) {
    testWidgets('$id $values', (tester) async {
      await pumpTool(tester, id, values: values);
      await tester.pump(liveDebounce);
      await tester.pumpAndSettle();
      for (final text in expected) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
