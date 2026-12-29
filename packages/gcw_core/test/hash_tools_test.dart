// Übersicht, Erkennung und Suche zu Hashes.
import 'package:gcw_core/domain/variables/variable_text.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

List<String> expand(String mask, String variables) => expandVariables(
  mask,
  (parseVariables(variables, 'variables') as Ok<Variables>).value,
).toList();

void main() {
  test('Übersicht', () async {
    final plain = await runOk('hashes_overview', {
      'input': 'GC Wizard',
    }) as SectionsOutput;
    final hashes = plain.sections[0].output as TableOutput;
    expect(hashes.rows, hasLength(31));
    expect((plain.sections[1].output as TableOutput).rows, hasLength(20));
    final md5 = await runOk('hashes', {'member': 'md5', 'input': 'GC Wizard'});
    expect(hashes.rows[2], ['member.hashes_md5', (md5 as TextOutput).value]);
    final keyed = await runOk('hashes_overview', {
      'input': 'a',
      'key': 'b',
    }) as SectionsOutput;
    expect(keyed.sections.single.labelKey, 'hashes_overview.hmac');
  });

  test('Erkennung', () async {
    final output = await runOk('hashes_identification', {
      'hash': 'EAF498C0 576778AB 60648148 D8A6FC66',
    }) as SectionsOutput;
    final names = [
      for (final [name] in (output.sections[0].output as TableOutput).rows)
        name,
    ];
    expect(
      names,
      containsAll([
        'member.hashes_md2',
        'member.hashes_md5',
        'member.hashes_ripemd128',
      ]),
    );
    expect(names, isNot(contains('member.hashes_sha1')));
    expect(
      (await runErr('hashes_identification', {'hash': 'xyz'})).code,
      'error_hashes_identification_hex',
    );
    expect(
      (await runErr('hashes_identification', {'hash': 'abc'})).code,
      'error_hashes_identification_length',
    );
  });

  group('Texte mit Variablen', () {
    test('Reihenfolge und Bereiche', () {
      expect(expand('A B', 'A=1-2\nB=5,3'), ['1 3', '1 5', '2 3', '2 5']);
      expect(expand('A', 'a: 4-10#3; '), ['4', '7', '10']);
      expect(expand('A', 'A=9-5#2'), ['5', '7', '9']);
      expect(expand('nichts', ''), ['nichts']);
    });

    test('Klammern begrenzen die Variablen', () {
      expect(expand('E [e]', 'E=7'), ['E 7']);
      expect(expand('Kirche X', 'X=1'), ['Kirche 1']);
      expect(expand('[AB][A]', 'A=1\nAB=2'), ['21']);
    });

    test('Fehler', () {
      for (final (text, code) in [
        ('A', 'syntax'),
        ('A=x', 'syntax'),
        ('A=1-9#0', 'syntax'),
        ('A=1\na=2', 'twice'),
        ('A=0-9999999', 'many'),
      ]) {
        final result = parseVariables(text, 'variables') as Err;
        expect(result.error.code, 'error_variables_$code');
      }
    });
  });

  group('Suche', () {
    test('Beispiele der alten App', () async {
      final short = await runOk('hashes_hashbreaker', {
        'hash': 'EAF498C0576778AB60648148D8A6FC66',
        'mask': 'ABC',
        'variables': 'A=1-3\nB=2,4,10',
      }) as TextOutput;
      expect(short.value, '210C');
      final coordinate = await runOk('hashes_hashbreaker', {
        'hash': '09c70fb216d5f22f5fcdca8bdf5870f585b1cb88',
        'algorithm': 'sha1',
        'mask': 'N49 32.[a][b][c] E010 59.[d][e][f]',
        'variables': 'a=3-5\nB=1-3\nc=6-8\nD=4-6\ne=7\nF=0-2',
      }) as TextOutput;
      expect(coordinate.value, 'N49 32.427 E010 59.472');
    });

    test('Fehler', () async {
      const md5 = '00000000000000000000000000000000';
      Future<String> error(String hash, String variables) async =>
          (await runErr('hashes_hashbreaker', {
            'hash': hash,
            'mask': 'ABC',
            'variables': variables,
          })).code;
      expect(await error('abc', ''), 'error_hashes_hashbreaker_hash');
      expect(await error(md5, ''), 'error_hashes_hashbreaker_nothing');
      expect(
        await error(md5, 'A=0-9999\nB=0-9999'),
        'error_hashes_hashbreaker_many',
      );
      expect(await error(md5, 'A=?'), 'error_variables_syntax');
    });
  });
}
