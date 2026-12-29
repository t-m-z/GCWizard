// Hebräische und milesische Zahlen.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/alphabet_number_systems/letters.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> _encode(String member, int number) async => _text(
  await runOk('alphabet_number_systems', {'member': member, 'number': number}),
);

Future<String> _decode(String member, String letters) async => _text(
  await runOk('alphabet_number_systems', {
    'member': member,
    'mode': 'decode',
    'letters': letters,
  }),
);

String _text(ToolOutput output) => (output as TextOutput).value;

void main() {
  test('jedes Mitglied hat eine Tabelle (EXT-037)', () {
    final tool = toolDefinitions.firstWhere(
      (t) => t.id == 'alphabet_number_systems',
    );
    expect(
      (tool.body as FamilyBody).members.map((m) => m.id),
      letterNumbers.keys,
    );
  });

  test('1 bis 999 hin und zurück, jede Zahl eindeutig', () {
    for (final MapEntry(key: member, value: system) in letterNumbers.entries) {
      for (final letters in [system.ones, system.tens, system.hundreds]) {
        expect(letters, hasLength(9), reason: member);
      }
      final all = [for (var n = 1; n < 1000; n++) system.encode(n)];
      expect(all.toSet(), hasLength(999), reason: member);
      for (var n = 1; n < 1000; n++) {
        expect((system.decode(all[n - 1]) as Ok<int>).value, n);
      }
    }
  });

  test('Hebräisch', () async {
    expect(await _encode('hebrew', 821), 'ףכא');
    expect(await _encode('hebrew', 400), 'ת');
    expect(await _decode('hebrew', 'ףכא'), '821');
    // Übliche Schreibweisen: 15 als 9 + 6, 784 als 400 + 300 + 80 + 4.
    expect(await _decode('hebrew', 'ט״ו'), '15');
    expect(await _decode('hebrew', 'תשפ"ד'), '784');
  });

  test('Milesisch', () async {
    expect(await _encode('milesian', 821), 'ωκα');
    expect(await _encode('milesian', 996), 'ϡϟς');
    expect(await _decode('milesian', 'ωκα'), '821');
    expect(await _decode('milesian', 'ΩΚΑʹ'), '821');
    expect(await _decode('milesian', 'χξϛ'), '666');
    expect(await _decode('milesian', 'ϠϘϜ'), '996');
  });

  test('Fehler', () async {
    final error = await runErr('alphabet_number_systems', {
      'member': 'milesian',
      'mode': 'decode',
      'letters': 'αx',
    });
    expect(error.code, 'error_alphabet_number_systems_character');
    expect(error.fields['character'], 'x');
    for (final number in [0, 1000]) {
      final range = await runErr('alphabet_number_systems', {
        'member': 'hebrew',
        'number': number,
      });
      expect(range.code, 'error_field_range');
    }
  });
}
