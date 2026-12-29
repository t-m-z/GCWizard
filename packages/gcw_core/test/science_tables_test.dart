// Periodensystem, DNA, Widerstände, IP-Schutzarten und Eiscodes: die Fälle der
// alten App, dazu berichtigte Werte.
import 'package:gcw_core/domain/periodic_table/periodic_table.dart';
import 'package:gcw_core/domain/resistor/resistor.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/texts_de.g.dart' as de;
import 'package:gcw_core/texts_en.g.dart' as en;
import 'package:gcw_core/tools/science/icecodes/logic/ice_codes.dart';
import 'package:gcw_core/tools/science/periodictable_dataview/definition.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<List<List<String>>> rows(
    String id,
    Map<String, Object?> values,
  ) async => ((await runOk(id, values)) as TableOutput).rows;

  Future<List<String?>> sections(
    String id,
    Map<String, Object?> values,
  ) async => [
    for (final section
        in ((await runOk(id, values)) as SectionsOutput).sections)
      section.output.copy,
  ];

  test('Symbole und Ordnungszahlen', () async {
    for (final (text, numbers) in [
      ('', ''),
      ('HHeLi', '1 2 3'),
      ('BeSTa', '4 16 73'),
      ('GeOCaCHe', '32 8 20 6 2'),
      ('GEOCaCHe', '□ □ 8 20 6 2'),
      ('GeOCache', '32 8 □'),
      ('GeO CaCHe', '32 8 20 6 2'),
    ]) {
      expect(
        (await runOk('atomicnumberstotext', {'text': text})).copy,
        numbers,
        reason: text,
      );
    }
    for (final (numbers, text) in [
      ('1 2 3', 'HHeLi'),
      ('4 16 73', 'BeSTa'),
      ('4 16 -1 119', 'BeS□□'),
    ]) {
      expect(
        (await runOk('atomicnumberstotext', {
          'mode': 'decode',
          'numbers': numbers,
        })).copy,
        text,
      );
    }
    expect(
      (await runOk('atomicnumberstotext', {
        'table': 'geocaching',
        'text': 'GmDcX',
      })).copy,
      '1 33 □',
    );
  });

  test('Elemente sind vollständig und passen zur Auswahl', () {
    expect(
      [for (final e in periodicElements) e.number],
      [for (var i = 1; i <= 118; i++) i],
    );
    final body = periodictableDataviewDefinition.body as FormBody;
    final options = body.fields.first.kind as ChoiceFieldKind;
    expect(
      [for (final option in options.options.skip(1)) option.id],
      [for (final e in periodicElements) e.symbol.toLowerCase()],
    );
  });

  test('Periodensystem: Listen', () async {
    Future<List<String>> names(Map<String, Object?> values) async => [
      for (final row in await rows('periodictable_dataview', values))
        row[1].split('.').last,
    ];
    expect(await names({}), hasLength(118));
    expect(await names({'filter': 'halogens'}), [
      'fluorine',
      'chlorine',
      'bromine',
      'iodine',
      'astatine',
      'tennessine',
    ]);
    expect(await names({'filter': 'liquid'}), [
      'bromine',
      'mercury',
      'copernicium',
    ]);
    expect(await names({'filter': 'subgroup_8'}), hasLength(12));
    expect(
      (await names({'attribute': 'density', 'descending': true})).first,
      'hassium',
    );
    expect(await names({'filter': 'noble_gases', 'attribute': 'half_life'}), [
      'oganesson',
      'radon',
    ]);
  });

  test('Periodensystem: berichtigte Werte', () async {
    Future<String> halfLife(String element) async {
      final output = (await runOk('periodictable_dataview', {
        'element': element,
      })) as SectionsOutput;
      return (output.sections.first.output as TableOutput).rows
          .firstWhere((row) => row.first.endsWith('half_life'))
          .last;
    }

    expect(await halfLife('ra'), '1602 a');
    expect(await halfLife('am'), '7370 a');
    expect(await halfLife('pa'), '32760 a');
    expect(await halfLife('bk'), '1380 a');
    expect(await halfLife('bi'), '1.9 · 10^19 a');
    expect(await halfLife('og'), '0.89 ms');
    expect(await halfLife('hs'), '1 h');
    expect(await halfLife('fe'), 'periodictable_dataview.stable');
    expect(periodicElements[28].boilingPoint, 2562);
    expect(periodicElements[49].isotope, 120);
  });

  test('Elements of Geocaching', () async {
    expect(
      await rows('elementsofgeocaching_dataview', {
        'filter': 'groundspeak',
        'descending': true,
      }),
      [
        ['6', 'geocaching_element.wherigo'],
        ['5', 'geocaching_element.waymarking'],
        ['2', 'geocaching_element.geocaching'],
      ],
    );
    final details = (await runOk('elementsofgeocaching_dataview', {
      'element': 'gm',
    })) as SectionsOutput;
    expect(
      (details.sections.single.output as TableOutput).rows.last.last,
      'periodic_table.color_green',
    );
  });

  test('DNA und mRNA schreiben', () async {
    for (final (text, mrna, unknown) in [
      ('HALLO', 'CAUGCUUUAUUA', 'O'),
      (
        'THE WORLD IS NOT FAIR',
        'ACUCAUGAAUGGCGAUUAGAUAUUUCUAAUACUUUCGCUAUUCGA',
        'O',
      ),
    ]) {
      expect(
        await sections('dna_nucleicacidsequence', {
          'input': text,
          'type': 'mrna',
        }),
        [mrna, unknown],
      );
      expect(await sections('dna_nucleicacidsequence', {'input': text}), [
        mrna.replaceAll('U', 'T'),
        unknown,
      ]);
    }
    expect(
      (await runOk('dna_nucleicacidsequence', {'input': 'AE'})).copy,
      'GCTGAA',
    );
  });

  test('DNA und mRNA lesen', () async {
    for (final (input, text) in [
      ('', ''),
      ('CAUGCUUUAUUA', 'HALL'),
      ('CATGCTTTATTA', 'HALL'),
      ('ACUCAUGAAUGGCGAUUAGAUAUUUCUAAUACUUUCGCUAUUC', 'THEWRLDISNTFAI'),
      ('THIS IS MY WORLD', ''),
      ('UAACAC', '<STOP>H'),
    ]) {
      expect(
        (await runOk('dna_nucleicacidsequence', {
          'mode': 'decode',
          'input': input,
        })).copy,
        text,
      );
    }
    expect(
      await sections('dna_nucleicacidsequence', {
        'mode': 'decode',
        'input': 'ATGCAC',
      }),
      ['MH', '<START>H'],
    );
  });

  test('Aminosäure-Kürzel', () async {
    expect(await sections('dna_aminoacids', {'input': 'HALLO'}), [
      'HISALALEULEU',
      'O',
    ]);
    for (final (input, text) in [
      ('HI', ''),
      ('HISAL', 'H'),
      ('His Ala, Lei', 'HA'),
      ('HISALALCYS', 'HAC'),
      ('HisalaLeULeu', 'HALL'),
      ('THRHISGLUTRPARGLEUASPILESERASNTHRPHEALAILEARG', 'THEWRLDISNTFAIR'),
    ]) {
      expect(
        (await runOk('dna_aminoacids', {
          'mode': 'decode',
          'input': input,
        })).copy,
        text,
      );
    }
    final table = await rows('dna_aminoacids_table', {});
    expect(table, hasLength(21));
    expect(
      [for (final row in table) ...row.last.split(' ')].toSet(),
      hasLength(64),
    );
  });

  test('Farbringe', () async {
    Future<List<String?>> read(
      List<String> digits,
      String multiplier, [
      String tolerance = 'none',
      String temperature = 'none',
      String prefix = 'none',
    ]) => sections('resistor_colorcodecalculator', {
      'first': digits[0],
      'second': digits[1],
      if (digits.length > 2) 'third': digits[2],
      'multiplier': multiplier,
      'tolerance': tolerance,
      'temperature': temperature,
      'prefix': prefix,
    });

    expect((await read(['yellow', 'violet'], 'red')).skip(1), [
      '4700 Ω ± 20 %',
      '3760 Ω – 5640 Ω',
    ]);
    expect(
      (await read(
        ['yellow', 'violet'],
        'red',
        'brown',
        'none',
        'kilo',
      )).skip(1),
      ['4.7 kΩ ± 1 %', '4.653 kΩ – 4.747 kΩ'],
    );
    expect(
      (await read(
        ['green', 'brown', 'brown'],
        'orange',
        'blue',
        'orange',
      )).skip(1),
      ['511000 Ω ± 0.25 %', '509722.5 Ω – 512277.5 Ω', '15 · 10⁻⁶/K'],
    );
    expect((await read(['blue', 'black'], 'pink'))[1], '0.06 Ω ± 20 %');
    expect(
      (await read(['green', 'blue', 'black'], 'black', 'grey_old'))[1],
      '560 Ω ± 0.05 %',
    );
    expect(resistorTolerances['grey'], 0.01);
  });

  test('EIA-96', () async {
    for (final (code, letter, value) in [
      (1, 'a', '100'),
      (42, 'a', '267'),
      (96, 'a', '976'),
      (42, 'y', '2.67'),
      (96, 'f', '97600000'),
      (1, 'z', '0.1'),
    ]) {
      final output = await runOk('resistor_eia96', {
        'code': code,
        'multiplier': letter,
      });
      expect(output.copy, value);
      expect(output.display, '$value Ω');
    }
  });

  test(
    'IP-Schutzarten und Eiscodes haben zu jedem Zeichen einen Text',
    () async {
      final cells = [
        for (final position in ['solids', 'water', 'access', 'supplement'])
          for (final row in await rows('ipcodes', {'position': position}))
            ...row.skip(1).where((cell) => cell.isNotEmpty),
        for (final code in iceCodes.keys)
          for (final row in await rows('icecodes', {'code': code})) row.last,
      ];
      expect(cells, hasLength(31 + 6 + 158));
      for (final cell in cells) {
        if (RegExp(r'^\d+/10$').hasMatch(cell)) continue;
        expect(en.texts, contains(cell));
        expect(de.texts, contains(cell));
      }
    },
  );
}
