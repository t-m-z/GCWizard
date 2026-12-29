// Farbräume und Farblisten. Die Werte der Farbräume stammen aus den Tests der
// alten App (`test/tools/science_and_technology/colors/logic`).
import 'dart:convert';
import 'dart:io';

import 'package:gcw_core/domain/colors/color_lists.dart';
import 'package:gcw_core/domain/colors/color_spaces.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/pantonecolorcodes/logic/colors.dart';
import 'package:gcw_core/tools/science/ralcolorcodes/logic/colors.dart';
import 'package:gcw_core/tools/science/xkcdcolorcodes/logic/colors.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

TableOutput table(ToolOutput output) =>
    (output as SectionsOutput).sections.last.output as TableOutput;

Future<List<List<String>>> search(String tool, String text) async =>
    table(await runOk(tool, {'search': text})).rows;

void main() {
  group('Farbräume', () {
    const values = {
      'rgb': [123, 230, 12],
      'hsv': [89.44954128440368, 94.78260869565218, 90.19607843137255],
      'hsl': [89.44954128440368, 90.08264462809918, 47.45098039215686],
      'hsi': [89.44954128440368, 90.13698630136986, 47.7124183006536],
      'yuv': [67.90392156862746, -31.09971230027, -17.255643198791645],
      'ycbcr': [164.70958823529412, 48.11083078829725, 96.57508880870465],
    };
    for (final MapEntry(key: id, value: parts) in values.entries) {
      test('$id wie in der alten App', () {
        final found = colorSpaceById(id)
            .fromRgb(const RgbColor(123, 230, 12).exact);
        for (final (i, part) in parts.indexed) {
          expect(found[i], closeTo(part, 1e-3));
        }
      });
    }

    for (final space in colorSpaces) {
      test('${space.id}: hin und zurück, alle Werte im Bereich', () {
        const steps = [0, 1, 46, 128, 200, 255];
        for (final red in steps) {
          for (final green in steps) {
            for (final blue in steps) {
              final color = RgbColor(red, green, blue);
              final parts = space.fromRgb(color.exact);
              final back = readColor(space.id, parts.join('; '));
              final exact = (back as Ok<Rgb>).value;
              expect(exact.red * 255, closeTo(red, 1e-6));
              expect(exact.green * 255, closeTo(green, 1e-6));
              expect(exact.blue * 255, closeTo(blue, 1e-6));
            }
          }
        }
      });
    }

    test('Schreibweisen', () {
      expect(readHexColor('#f80'), const RgbColor(255, 136, 0));
      expect(readHexColor('FF8800'), const RgbColor(255, 136, 0));
      expect(readHexColor('#ff88'), isNull);
      expect(readColorNumbers('1,2,3', 3), [1, 2, 3]);
      expect(readColorNumbers('1, 2, 3', 3), [1, 2, 3]);
      expect(readColorNumbers('1 2 3', 3), [1, 2, 3]);
      expect(readColorNumbers('12,5; 30; 40', 3), [12.5, 30, 40]);
      expect(readColorNumbers('12.5, 30, 40', 3), [12.5, 30, 40]);
      expect(readColorNumbers('1, 2', 3), isNull);
      expect(readColorNumbers('a, 2, 3', 3), isNull);
    });
  });

  group('Tool colors', () {
    test('zeigt die Farbe in allen Farbräumen', () async {
      final output = await runOk('colors', {
        'space': 'cmyk',
        'value': '0, 50, 100, 0',
      }) as SectionsOutput;
      expect(output.sections, hasLength(3));
      expect((output.sections[1].output as TextOutput).value, '#FF8000');
      final rows = table(output).rows;
      expect(rows, hasLength(colorSpaces.length));
      expect(rows.first, ['colors.space_rgb', '255; 127.5; 0']);
    });

    test('# ist immer hexadezimal', () async {
      final output = await runOk('colors', {
        'space': 'hsv',
        'value': '#0F0',
      }) as SectionsOutput;
      expect((output.sections[1].output as TextOutput).value, '#00FF00');
    });

    test('Fehler', () async {
      for (final (space, value, code) in [
        ('hex', '12', 'error_color_hex'),
        ('rgb', '1, 2', 'error_color_numbers'),
        ('rgb', '1, 2, 256', 'error_color_range'),
        ('ycbcr', '0, 128, 128', 'error_color_range'),
      ]) {
        final error = await runErr('colors', {'space': space, 'value': value});
        expect(error.code, code, reason: '$space $value');
      }
    });
  });

  group('Farblisten', () {
    test('Umfang', () {
      expect(ralColors, hasLength(213));
      expect(xkcdColors, hasLength(949));
      expect(pantoneColors, hasLength(1342));
      expect(pantoneColors['100'], isNotNull);
      expect(pantoneColors['877'], 0x8A8D8F);
      expect(xkcdColors["robin's egg blue"], isNotNull);
      expect(xkcdColors['blue/green'], isNotNull);
    });

    test('RAL-Namen der Suche stehen auch in den Texten', () {
      Map<String, Object?> read(String path) =>
          jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
      final english = read('lib/tools/science/ralcolorcodes/l10n/en.arb');
      final german = read('lib/l10n/app_de.arb');
      for (final MapEntry(:key, :value) in ralColors.entries) {
        expect(german['ralcolorcodes.name_$key'], value.$2);
        expect(english['ralcolorcodes.name_$key'], value.$3);
      }
    });

    test('nach Nummer und Namen', () async {
      expect((await search('ralcolorcodes', '9017')).single, [
        '9017',
        'ralcolorcodes.name_9017',
        '#2A292A',
      ]);
      expect((await search('ralcolorcodes', 'ral 9017')), hasLength(1));
      expect(
        await search('ralcolorcodes', 'Verkehrsschwarz'),
        await search('ralcolorcodes', 'traffic black'),
      );
      expect((await search('pantonecolorcodes', 'cool gray')).length, 11);
      expect(
        (await search('xkcdcolorcodes', 'Robins Egg')).first.first,
        "robin's egg",
      );
    });

    test('nach Farbe: die ähnlichste zuerst', () async {
      final exact = await search('pantonecolorcodes', '#8A8D8F');
      expect(exact, hasLength(similarColorCount));
      expect(exact.first, ['877', '#8A8D8F']);
      // Ohne genauen Treffer fand die alte App bei Pantone nie etwas.
      expect(
        (await search('pantonecolorcodes', '138, 141, 144')).first.first,
        '877',
      );
      expect(
        await search('xkcdcolorcodes', 'E50000'),
        await search('xkcdcolorcodes', '229 0 0'),
      );
      expect((await search('xkcdcolorcodes', '#e50000')).first.first, 'red');
    });

    test('Fehler', () async {
      expect(
        (await runErr('ralcolorcodes', {'search': 'gibtesnicht'})).code,
        'error_color_not_found',
      );
      expect(
        (await runErr('ralcolorcodes', {'search': '#12'})).code,
        'error_color_hex',
      );
      expect(
        (await runErr('ralcolorcodes', {'search': '300, 0, 0'})).code,
        'error_color_range',
      );
    });
  });
}
