// AMSCO-Chiffre (Fälle aus der alten App) und das verwendete Gitter.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Map<String, Object?> values(
    String mode,
    String input,
    String key,
    bool one,
  ) => {
    'mode': mode,
    'input': input,
    'key': key,
    'first_entry': one ? 'one' : 'two',
  };

  Future<List<String?>> run(
    String mode,
    String input,
    String key,
    bool one,
  ) async {
    final output = await runOk('amsco', values(mode, input, key, one));
    return [for (final s in (output as SectionsOutput).sections) s.output.copy];
  }

  const text = 'Beispielklartext';
  const long = 'Beispielklartext und noch mehr Text';
  for (final (plain, key, one, cipher) in const [
    (text, '52413', false, 'ITEILAELXSPRBEKT'),
    (text, ' 52413 ', false, 'ITEILAELXSPRBEKT'),
    (text, '524136', false, 'IXIRELTSPTEBELAK'),
    (text, '2413', false, 'SPLATBEELTEIRIKX'),
    (long, '524136', false, 'IXMIROXELTUEHSPTECHTBELADNTEKNR'),
    (long, '524136', true, 'PIEXHMEIARNOEXETESTCTBLDTLKUNHR'),
  ]) {
    test('$key, ein Zeichen zuerst: $one', () async {
      expect((await run('encode', plain, key, one)).first, cipher);
      expect(
        (await run('decode', cipher.toLowerCase(), key, one)).first,
        plain.replaceAll(' ', '').toUpperCase(),
      );
    });
  }

  test('Gitter in der Reihenfolge des Schlüssels', () async {
    const grid =
        '2  4  1  3\n'
        'BE I  SP I\n'
        'EL K  LA R\n'
        'TE X  T';
    expect((await run('encode', text, '2413', false)).last, grid);
    expect((await run('decode', 'splatBeelteirikx', '2413', false)).last, grid);
  });

  test('ungültige Schlüssel', () async {
    for (final key in ['', '524137', '52413A', '5243', '521431', '10']) {
      for (final mode in ['encode', 'decode']) {
        final error = await runErr('amsco', values(mode, text, key, false));
        expect(error.code, 'error_amsco_key', reason: key);
        expect(error.fields['field'], 'key');
      }
    }
  });

  test('ohne Text kein Ergebnis und kein Fehler', () async {
    for (final input in ['', ' ']) {
      expect(
        (await runOk('amsco', values('encode', input, '12', true))).copy,
        '',
      );
    }
    expect((await runOk('amsco', values('encode', '', '', true))).copy, '');
  });
}
