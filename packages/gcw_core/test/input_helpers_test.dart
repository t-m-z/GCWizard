// Tauschknopf (`FieldSpec.swapWith`) und Hinweis bei zu kurzem Schlüssel.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  test('Getauscht wird nur zwischen gleichartigen Feldern', () {
    final pairs = <String>[];
    for (final tool in toolDefinitions) {
      final fields = tool.body.fields;
      for (final (i, field) in fields.indexed) {
        if (field.swapWith == null) continue;
        final at = '${tool.id}.${field.id}';
        pairs.add(at);
        final other = fields.indexWhere((f) => f.id == field.swapWith);
        expect(other, greaterThan(i), reason: at);
        expect(fields[other].kind.runtimeType, field.kind.runtimeType);
        expect([field.mode, field.when], [null, null], reason: at);
        expect([fields[other].mode, fields[other].when], [null, null]);
        if (field.kind case UnitFieldKind(
          :final category,
          :final categoryField,
        )) {
          final kind = fields[other].kind as UnitFieldKind;
          expect(
            [kind.category, kind.categoryField],
            [category, categoryField],
          );
        }
      }
    }
    expect(pairs, unorderedEquals(['polybios.rows', 'unit_converter.from']));
  });

  Future<TextOutput> output(String id, String mode, String input, String key) =>
      runOk(id, {
        'mode': mode,
        'input': input,
        'key': key,
      }).then((output) => output as TextOutput);

  const notice = 'crypto.key_too_short';

  for (final (id, mode, input, key, expected) in [
    ('onetimepad', 'encode', 'HALLO', 'ABC', notice),
    ('onetimepad', 'encode', 'HA-LL O', 'ABCDE', null),
    ('onetimepad', 'decode', 'HALLO', '1,2,3', notice),
    ('onetimepad', 'encode', 'HALLO', 'ABCDEFG', null),
    ('onetimepad', 'encode', 'HALLO', '', null),
    for (final id in ['tapir', 'jupiter', 'zebra', 'code_535', 'juno', 'hva'])
      for (final mode in ['encode', 'decode']) ...[
        (id, mode, mode == 'encode' ? 'ABE' : '05183', '1234', notice),
        (id, mode, mode == 'encode' ? 'ABE' : '05183', '12345 67890', null),
        (id, mode, mode == 'encode' ? 'ABE' : '05183', '', null),
      ],
  ]) {
    test('$id $mode mit Schlüssel „$key“', () async {
      final result = await output(id, mode, input, key);
      expect(result.noticeKey, expected);
      expect(result.copy, isNot(contains(notice)));
    });
  }
}
