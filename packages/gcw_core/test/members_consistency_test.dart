// EXT-037: Daten (`members_data.dart`) und Funktionen (`members.dart`) einer
// Familie müssen dieselben IDs führen, und jedes Label muss im englischen
// Katalog stehen. Fehlt eine Seite, ist dieser Test rot – nicht erst die App
// zur Laufzeit.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/domain/number_sequences/members.dart';
import 'package:gcw_core/domain/number_sequences/members_data.dart';
import 'package:gcw_core/tools/crypto/multi_tool/members.dart';
import 'package:gcw_core/tools/crypto/multi_tool/members_data.dart';
import 'package:test/test.dart';

void main() {
  // Ein Record je Familie: Name, Daten-IDs, Funktions-IDs, Labels.
  final families = [
    (
      name: 'Multitool',
      data: multiToolMembers,
      functions: multiToolDecoders.keys,
    ),
    (
      name: 'Zahlenfolgen',
      data: numberSequenceMembers,
      functions: numberSequences.keys,
    ),
  ];

  for (final family in families) {
    test('${family.name}: Daten und Funktionen haben dieselben IDs', () {
      final ids = family.data.map((choice) => choice.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'IDs eindeutig');
      expect(family.functions.toSet(), ids.toSet());
    });

    test('${family.name}: jedes Label steht im englischen Katalog', () {
      for (final choice in family.data) {
        expect(englishTexts, contains(choice.labelKey));
        for (final key in choice.keywords) {
          expect(englishTexts, contains(key));
        }
      }
    });
  }
}
