// Zahlzeichen: Babylonier, Maya, Schadoks, Zisterzienser, Zamonien und die
// Schrift aus „Predator“.
import 'package:gcw_core/domain/calendars/maya.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/_common/maya_signs.dart';
import 'package:gcw_core/tools/crypto/babylonnumbers/logic/babylon_signs.dart';
import 'package:gcw_core/tools/crypto/cistercian/logic/cistercian_signs.dart';
import 'package:gcw_core/tools/crypto/predator/logic/predator_signs.dart';
import 'package:gcw_core/tools/crypto/shadoksnumbers/logic/shadoks_signs.dart';
import 'package:gcw_core/tools/crypto/zamoniannumbers/run.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<SectionsOutput> _decode(String id, String segments) async =>
    await runOk(id, {'mode': 'decode', 'segments': segments}) as SectionsOutput;

ToolOutput _section(SectionsOutput output, String key) =>
    output.sections.firstWhere((s) => s.labelKey == key).output;

String _text(SectionsOutput output, [String key = 'result']) =>
    (_section(output, key) as TextOutput).value;

void main() {
  group('Zahlensysteme', () {
    for (final (id, signs) in [
      ('babylonnumbers', babylonSigns),
      ('mayanumbers', mayaSigns),
      ('shadoksnumbers', shadoksSigns),
    ]) {
      test('$id: jede Ziffer und zurück', () {
        for (var digit = 0; digit < signs.base; digit++) {
          expect(signs.valueOf(signs.signOf(digit)), digit);
        }
      });

      test('$id: jedes Segment ist antippbar', () {
        final ids = {for (final s in signs.input.scene(const {}).shapes) ?s.id};
        expect(ids, signs.input.segments.toSet());
      });

      test('$id: keine Zahl', () async {
        expect((await runErr(id, {'number': '1,5'})).fields['field'], 'number');
        expect((await runErr(id, {'number': '-1'})).fields['field'], 'number');
      });
    }

    for (final (id, number, digits, segments) in [
      ('babylonnumbers', '3661', '1 1 1', 'f f f'),
      ('babylonnumbers', '7200', '2 0 0', 'fg - -'),
      ('mayanumbers', '419', '1 0 19', 'd - abcdefg'),
      ('shadoksnumbers', '27', '1 2 3', 'b bc bcd'),
      ('shadoksnumbers', '4', '1 0', 'b a'),
    ]) {
      test('$id: $number', () async {
        final signs = await runOk(id, {'number': number}) as SectionsOutput;
        expect(_text(signs, 'number_signs.digits'), digits);
        final scenes = _section(signs, 'display.signs') as SceneOutput;
        expect(scenes.scenes, hasLength(digits.split(' ').length));
        final read = await _decode(id, segments);
        expect(_text(read), number);
        expect(_text(read, 'number_signs.digits'), digits);
      });
    }

    test('Schadoks sprechen Ziffern', () async {
      final output =
          await runOk('shadoksnumbers', {'number': '27'}) as SectionsOutput;
      expect(_text(output, 'shadoksnumbers.words'), 'BUZOMEU');
    });

    test('Schadoks: Kreis und Striche schließen sich aus', () {
      final input = shadoksSigns.input;
      expect(input.tapped('a', 'b'), 'b');
      expect(input.tapped('bc', 'a'), 'a');
      expect(input.tapped('b', 'c'), 'bc');
    });
  });

  group('Zisterzienser', () {
    test('0 bis 9999 und zurück', () {
      final seen = <String>{};
      for (var number = 0; number < 10000; number++) {
        final sign = cistercianSign(number);
        expect(cistercianNumber(sign), number);
        expect(seen.add(cistercianInput.writeDisplay(sign)), isTrue);
      }
    });

    test('mehrere Zahlen', () async {
      final output = await runOk('cistercian', {
        'input': '11, 202 und 0',
      }) as SectionsOutput;
      expect(_text(output, 'display.codes'), 'abk jkm k');
      expect(_text(await _decode('cistercian', 'abk jkm k')), '11 202 0');
    });

    test('kein Zeichen', () async {
      expect(_text(await _decode('cistercian', 'ab bhk')), '□ □');
      final error = await runErr('cistercian', {'input': '5 10000'});
      expect(error.code, 'error_cistercian_max');
      expect(error.fields['number'], '10000');
    });

    test('Antippen setzt den Stab dazu', () {
      expect(cistercianInput.tapped('', 'a'), 'ak');
      expect(cistercianInput.tapped('ak', 'k'), 'ak');
      expect(cistercianInput.tapped('k', 'k'), '');
    });
  });

  group('Predator', () {
    // Nach den Bildern der Symboltabelle.
    test('drei Paare sehen gleich aus', () {
      final signs = <String, List<String>>{};
      for (final char
          in 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
              .split('')) {
        final sign = predatorInput.writeDisplay(predatorCode.segmentsOf(char)!);
        (signs[sign] ??= []).add(char);
      }
      expect(signs.values.where((chars) => chars.length > 1), [
        ['d', 'B'],
        ['s', 'y'],
        ['t', 'C'],
      ]);
    });

    test('q, r und V', () async {
      final output =
          await runOk('predator', {'input': 'qrV'}) as SectionsOutput;
      expect(_text(output, 'display.codes'), 'bdgik dhk bcdfhj');
      final read = await _decode('predator', 'bdgik dhk bcdfhj a dfghik');
      expect(_text(read), 'qrV□y');
      expect((_section(read, 'display.also') as TableOutput).rows, [
        ['dfghik', 'y, s'],
      ]);
    });
  });

  group('Maya-Kalender', () {
    Future<Map<String, String>> dates(Map<String, Object?> values) async {
      final output = await runOk('mayacalendar', values) as SectionsOutput;
      return {
        for (final [name, value]
            in (_section(output, 'mayacalendar.dates') as TableOutput).rows)
          name.substring('mayacalendar.'.length): value,
      };
    }

    test('Beginn der Zählung und Ende des 13. Baktun', () async {
      expect(await dates({'number': '0'}), {
        'days': '0',
        'long_count': '0.0.0.0.0',
        'tzolkin': '4 Ahau',
        'haab': '8 Cumhu',
        'julian_day': '584283',
        'gregorian': '-3113-08-11',
        'julian': '-3113-09-06',
      });
      final end = await dates({'mode': 'decode', 'segments': 'bcdef - - - -'});
      expect(end['long_count'], '13.0.0.0.0');
      expect(end['days'], '1872000');
      expect(end['tzolkin'], '4 Ahau');
      expect(end['haab'], '3 Kankin');
      expect(end['gregorian'], '2012-12-21');
    });

    test('andere Korrelation', () async {
      final row = await dates({'number': '0', 'correlation': 'smiley'});
      expect(row['julian_day'], '482699');
    });

    test('Stellen und zurück', () {
      for (var days = 0; days < 200000; days += 7) {
        expect(mayaDaysOf(mayaLongCountDigits(days)), days);
      }
      expect(mayaDaysOf([18, 0]), isNull);
    });

    test('Fehler', () async {
      final uinal = await runErr('mayacalendar', {
        'mode': 'decode',
        'segments': 'd abcdef -',
      });
      expect(uinal.code, 'error_mayacalendar_uinal');
      expect(uinal.fields['value'], 18);
      for (final values in [
        {'number': '99999999999999999999'},
        {'number': '99999999'},
        {'mode': 'decode', 'segments': 'd ${'- ' * 40}'},
      ]) {
        final error = await runErr('mayacalendar', values);
        expect(error.code, 'error_mayacalendar_range');
        expect(error.fields['max'], 99999999 - 584283);
      }
    });
  });

  group('Zamonien', () {
    test('Dezimal und Oktal, Text dazwischen entfällt', () async {
      final octal = await runOk('zamoniannumbers', {'number': 'N 8, 52 0'});
      expect((octal as TextOutput).value, '10 64 0');
      final decimal = await runOk('zamoniannumbers', {
        'mode': 'decode',
        'octal': '10 64 0',
      });
      expect((decimal as TextOutput).value, '8 52 0');
    });

    test('8 und 9 sind keine Oktalziffern', () async {
      final error = await runErr('zamoniannumbers', {
        'mode': 'decode',
        'octal': '17 18',
      });
      expect(error.code, 'error_zamoniannumbers_digit');
      expect(error.fields['number'], '18');
    });

    test('Symbole gehören beim Verschlüsseln zum Ergebnis', () {
      const tool = ZamonianNumbersTool();
      expect(tool.symbolText({'mode': 'encode', 'number': '8'}), '10');
      expect(tool.symbolText({'mode': 'decode', 'octal': '10'}), isNull);
    });
  });
}
