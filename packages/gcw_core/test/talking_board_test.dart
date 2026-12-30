// Sprechtafel der Bundeswehr: Authentisierung und Verschleierung.
import 'dart:convert';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _columns = 'IXSYUKFQDGEVC', _rows = 'OZJRPWMATLBNH';
const _table =
    '54 15 25 31 02 85 35 26 14 33 05 58 47 32 39 49 88 10 23 78 82 08 92 91 '
    '73 56 09 43 80 81 69 74 35 52 53 67 34 71 62 76 42 29 63 27 16 30 17 12 '
    '06 99 37 97 46 84 68 90 89 59 48 21 65 44 86 07 20';

ToolOutput _section(ToolOutput output, String key) => (output as SectionsOutput)
    .sections
    .firstWhere((section) => section.labelKey == key)
    .output;

bool _has(ToolOutput output, String key) => (output as SectionsOutput).sections
    .any((section) => section.labelKey == key);

FileValue _file(String json) =>
    FileValue('board.json', Uint8List.fromList(utf8.encode(json)));

void main() {
  group('Authentisierung', () {
    const id = 'bundeswehr_talkingboard_auth';
    const base = {
      'call_sign': 'Tiger',
      'letter': 'y',
      'columns': _columns,
      'rows': _rows,
      'table': _table,
      'seed': 7,
    };
    Future<String> check(
      String code, [
      Map<String, Object> more = const {},
    ]) async => (_section(
      await runOk(id, {...base, 'code': code, ...more}),
      'bundeswehr_talkingboard_auth.result',
    ) as TableOutput).rows.first.last;

    test('prüfen', () async {
      for (final code in ['CJ ZG OI', 'jcgzio', 'CJ OI ZG']) {
        expect(await check(code), endsWith('.correct'), reason: code);
      }
      for (final code in ['ER AN IN', 'CJ ZG ZG', 'IX ZG OI', 'CJ IX OI']) {
        expect(await check(code), endsWith('.wrong'), reason: code);
      }
      expect(await check('CJ ZG OI', {'letter': 'v'}), endsWith('.wrong'));
      expect(
        await check('CJ ZG OI', {'call_sign': 'ANTON'}),
        endsWith('.wrong'),
      );
      // Der erste Buchstabe B hat keine Zeile in der Authentisierungstabelle.
      expect(
        await check('VO ZG OI', {'call_sign': 'BERTA'}),
        endsWith('.wrong'),
      );
    });

    test('erstellen und wieder prüfen', () async {
      for (var seed = 0; seed < 30; seed++) {
        final output = await runOk(id, {
          ...base,
          'task': 'create',
          'sign_letter': 'i',
          'seed': seed,
        });
        final code = _section(
          output,
          'bundeswehr_talkingboard_auth.code',
        ).copy!;
        expect(await check(code), endsWith('.correct'), reason: code);
        expect(_has(output, 'talking_board.columns'), isFalse);
      }
    });

    test('alle Paare wie in der alten App', () async {
      final output = await runOk(id, {
        ...base,
        'task': 'create',
        'sign_letter': 'I',
      });
      expect(
        _section(output, 'bundeswehr_talkingboard_auth.choices').copy,
        'I: CJ JC DB BD\n'
        '8: DO OD GZ ZG EJ JE VR RV CP PC IW WI XM MX SA AS YT TY UL LU KB BK '
        'FN NF QH HQ\n'
        '0: IO OI XZ ZX SJ JS YR RY UP PU KW WK FM MF QA AQ DT TD GL LG EB BE '
        'VN NV CH HC',
      );
    });

    test('eine zufällige Tafel lässt sich speichern und laden', () async {
      final output = await runOk(id, {
        'task': 'create',
        'call_sign': 'TIGER',
        'sign_letter': 'E',
        'seed': 99,
      });
      final code = _section(output, 'bundeswehr_talkingboard_auth.code').copy!;
      final columns = _section(output, 'talking_board.columns').copy!;
      final rows = _section(output, 'talking_board.rows').copy!;
      expect('$columns$rows'.split('').toSet(), hasLength(26));
      final codes = _section(output, 'talking_board.table').copy!.split(' ');
      expect(codes.toSet(), hasLength(65));
      final saved = _section(output, 'talking_board.saved') as BinaryOutput;
      final again = await runOk(id, {
        'call_sign': 'TIGER',
        'code': code,
        'seed': 1,
        'file': FileValue('b.json', saved.bytes),
      });
      expect(
        (_section(
          again,
          'bundeswehr_talkingboard_auth.result',
        ) as TableOutput).rows.first.last,
        endsWith('.correct'),
      );
    });

    test('Fehler', () async {
      Future<(String, Object?)> error(Map<String, Object> more) async {
        final failure = await runErr(id, {...base, ...more});
        return (
          failure.code.replaceFirst('error_', ''),
          failure.fields['field'],
        );
      }

      const code = {'code': 'CJ ZG OI'};
      expect(await error({'call_sign': ' '}), ('${id}_call_sign', 'call_sign'));
      expect(await error({}), ('${id}_code', 'code'));
      expect(await error({'code': 'CJ ZG'}), ('${id}_code', 'code'));
      expect(await error({'code': 'CJ ZG O1'}), ('${id}_code', 'code'));
      expect(await error({...code, 'columns': '', 'rows': ''}), (
        '${id}_board',
        'columns',
      ));
      expect(await error({...code, 'table': ''}), ('${id}_table', 'table'));
      expect(await error({...code, 'columns': 'ABC'}), (
        'talking_board_edge',
        'columns',
      ));
      expect(await error({...code, 'rows': 'OZJRPWMATLBNI'}), (
        'talking_board_twice',
        'rows',
      ));
      expect(await error({...code, 'table': '1 2 3'}), (
        'talking_board_table',
        'table',
      ));
      const create = {'task': 'create'};
      expect(await error(create), ('${id}_sign_letter', 'sign_letter'));
      expect(await error({...create, 'sign_letter': 'O'}), (
        '${id}_sign_letter',
        'sign_letter',
      ));
      expect(
        await error({...create, 'call_sign': 'BERTA', 'sign_letter': 'B'}),
        ('${id}_no_row', 'sign_letter'),
      );
    });
  });

  group('Verschleierung', () {
    const id = 'bundeswehr_talkingboard_code';
    const board = {'columns': _columns, 'rows': _rows};
    Future<String> decode(String text) async => _section(
      await runOk(id, {'mode': 'decode', 'input': text, ...board}),
      'bundeswehr_talkingboard_code.input',
    ).copy!;

    test('Beispiel aus GC7DF7R', () async {
      expect(
        await decode('SP OK UR SO PF SA HU FM ZV BU VA RG AE VL QH'),
        'N51 22850 E7 46328'.replaceAll(' ', ''),
      );
      expect(
        await decode(
          'TV ZG VF OC EH ZZ KA KO XM EU XZ AG XX QZ DH BU YM WZ DB AC',
        ),
        isNotEmpty,
      );
    });

    test(
      'Paare vom selben Rand bedeuten nichts, die erste Ecke ist 0',
      () async {
        expect(await decode('IX OZ'), '');
        expect(await decode('IO oi IX'), '00');
      },
    );

    test('hin und zurück', () async {
      const text = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      for (var seed = 0; seed < 40; seed++) {
        final output = await runOk(id, {
          'mode': 'encode',
          'input': 'abc $text',
          'seed': seed,
          ...board,
        });
        expect(
          await decode(
            _section(output, 'bundeswehr_talkingboard_code.input').copy!,
          ),
          'ABC$text',
        );
      }
    });

    test('Datei der alten App', () async {
      final output = await runOk(id, {
        'mode': 'decode',
        'input': 'SP',
        'file': _file(
          '{\n  "xAxisNumeralCode" : "$_columns",\n'
          '  "yAxisNumeralCode" : "$_rows",\n'
          '  "AuthentificationCode" : ""\n}',
        ),
      });
      expect(_section(output, 'bundeswehr_talkingboard_code.input').copy, 'N');
      expect(_section(output, 'talking_board.columns').copy, _columns);
    });

    test('Fehler', () async {
      Future<String> error(Map<String, Object> values) async =>
          (await runErr(id, values)).code;
      expect(
        await error({'mode': 'encode', 'input': 'Ä', 'seed': 1}),
        'error_${id}_sign',
      );
      expect(
        await error({'mode': 'decode', 'input': 'IO'}),
        'error_${id}_board',
      );
      for (final text in ['IOX', 'I0 AB']) {
        expect(
          await error({'mode': 'decode', 'input': text, ...board}),
          'error_${id}_pairs',
        );
      }
      for (final json in ['x', '[]', '{"xAxisNumeralCode":"A"}']) {
        expect(
          await error({'mode': 'decode', 'input': 'IO', 'file': _file(json)}),
          'error_talking_board_file',
        );
      }
    });
  });
}
