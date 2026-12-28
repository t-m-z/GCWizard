// Burrows-Wheeler-Transformation (Fälle aus der alten App).
// https://www.cs.cmu.edu/~ckingsf/bioinfo-lectures/bwt.pdf
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  const id = 'burrowswheeler';
  const bySymbol = {'index_type': 'symbol'};

  Future<String?> bySymbolRun(String mode, String input) async =>
      (await runOk(id, {'mode': mode, 'input': input, ...bySymbol})).copy;

  const wenn =
      'wenn-fliegen-hinter-fliegen-fliegen-fliegen-fliegen-fliegen-nach';
  for (final (plain, cipher, index) in const [
    ('banana#', 'annb#aa', 5),
    ('appellee#', 'e#elplepa', 2),
    ('dogwood#', 'do#oodwg', 3),
    ('^ANANAS^', '^NNAAA^S', 7),
    ('Wikipedia!', 'a!iepdWkii', 2),
    ('helene', 'nhleee', 4),
    (
      'Koordinaten N52.27.456 E13.08.123',
      '6n3827..E51.12.N4520 3 nrtdeiKooa',
      22,
    ),
    (
      wenn,
      'rnnnnnnnnaiiiiiiggggggwt------eeeeee-cllllllhffffffeeeneee-eienh',
      64,
    ),
    ('ABAB', 'BBAA', 2),
    ('A', 'A', 1),
  ]) {
    test('Nummer: $plain', () async {
      final output = await runOk(id, {'input': plain}) as SectionsOutput;
      expect(output.sections.map((s) => s.output.copy), [cipher, '$index']);
      final values = {'mode': 'decode', 'input': cipher, 'index': index};
      expect((await runOk(id, values)).copy, plain);
    });
  }

  for (final (plain, cipher) in const [
    ('^ANANAS^', '^NNAAA#^S'),
    ('Wikipedia!', 'a#!iepdWkii'),
    ('helene', 'nhl#eee'),
    ('Koordinaten N52.27.456 E13.08.123', '6n3827..E51.12.N4520 #3 nrtdeiKooa'),
    (wenn, 'rnnnnnnnnaiiiiiiggggggwt------eeeeee-cllllllhffffffeeeneee-eien#h'),
  ]) {
    test('Zeichen: $plain', () async {
      expect(await bySymbolRun('encode', plain), cipher);
      expect(await bySymbolRun('decode', cipher), plain);
    });
  }

  test('jedes Zeichen darf Index sein, auch eine Ziffer', () async {
    const digit = {...bySymbol, 'symbol': '5'};
    expect((await runOk(id, {'input': 'helene', ...digit})).copy, 'nhl5eee');
    expect(
      (await runOk(id, {'mode': 'decode', 'input': 'nhl5eee', ...digit})).copy,
      'helene',
    );
    const letter = {...bySymbol, 'symbol': 'h', 'mode': 'decode'};
    expect((await runOk(id, {'input': 'nhleee', ...letter})).copy, 'elele');
  });

  test('ohne Text kein Ergebnis und kein Fehler', () async {
    for (final mode in ['encode', 'decode']) {
      expect((await runOk(id, {'mode': mode, 'input': ''})).copy, '');
      expect(await bySymbolRun(mode, ''), '');
    }
    expect(await bySymbolRun('decode', '#'), '');
  });

  for (final (values, code, field) in const [
    (
      {...bySymbol, 'symbol': ''},
      'error_burrowswheeler_symbol_length',
      'symbol',
    ),
    (
      {...bySymbol, 'symbol': 'h'},
      'error_burrowswheeler_symbol_in_text',
      'symbol',
    ),
    (
      {...bySymbol, 'mode': 'decode'},
      'error_burrowswheeler_symbol_count',
      'symbol',
    ),
    (
      {...bySymbol, 'mode': 'decode', 'symbol': 'e'},
      'error_burrowswheeler_symbol_count',
      'symbol',
    ),
    (
      {...bySymbol, 'mode': 'decode', 'input': 'helene#'},
      'error_burrowswheeler_symbol_last',
      'input',
    ),
    ({'mode': 'decode', 'index': 7}, 'error_burrowswheeler_index', 'index'),
  ]) {
    test('$code: $values', () async {
      final error = await runErr(id, {'input': 'helene', ...values});
      expect(error.code, code);
      expect(error.fields['field'], field);
    });
  }
}
