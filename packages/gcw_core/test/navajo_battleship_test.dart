// Navajo, Schiffe versenken, Major-System, Punycode, Gade, GC-Code,
// Eingeschlossene Flächen und Pokémon-Code. Die meisten Werte stammen aus den
// Tests der alten App.
import 'dart:convert';

import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/domain/formulas/formula_group.dart';
import 'package:gcw_core/domain/navajo/navajo.dart';
import 'package:gcw_core/domain/navajo/navajo_dictionary.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Texte aller Abschnitte des Ergebnisses.
Future<List<String>> _run(String tool, Map<String, Object> values) async =>
    switch (await runOk(tool, values)) {
      SectionsOutput(:final sections) => [
        for (final section in sections)
          switch (section.output) {
            TableOutput(:final rows) => rows.map((r) => r.join()).join(' '),
            final output => output.copy ?? output.display,
          },
      ],
      final output => [output.display],
    };

/// Tool → Eingaben, Ergebnis (erster Abschnitt).
const _cases = <String, List<(Map<String, Object>, String)>>{
  'navajo': [
    ({'mode': 'decode', 'input': 'A-WOH GLOE-IH A-KHA'}, 'TWO'),
    ({'mode': 'decode', 'input': 'MOASI LIN  BE .  XYZ'}, 'CH D. □'),
    ({'mode': 'decode', 'input': 'gah-tso big'}, '□'),
    (
      {
        'mode': 'decode',
        'source': 'dictionary',
        'input': 'GAH-TSO BIG BILH-LA DI SO-NA-KIH  LIN',
      },
      'ARE BEYOND MAJOR GEN. H',
    ),
    (
      {
        'mode': 'encode',
        'source': 'dictionary',
        'input': 'Lt. Colonel dig in!',
      },
      'CHE-CHIL-BE-TAH-BESH-LEGAI  LE-EH-GADE !',
    ),
    (
      {
        'mode': 'encode',
        'source': 'dictionary',
        'input': 'expect scarlet except',
      },
      'NA-WOL-NE  LHE-CHI  NEH-DIH',
    ),
    (
      {'mode': 'decode', 'source': 'dictionary', 'input': 'NA-WOL-NE  LHE-CHI'},
      'EXPECT SCARLET',
    ),
    ({'mode': 'encode', 'input': 'zq 5'}, 'BESH-DO-TLIZ CA-YEILTH  5'),
  ],
  'major_system': [
    ({'input': ''}, ''),
    ({'input': 'Majorsystem'}, '3640013'),
    ({'input': 'geocaching'}, '77627'),
    ({'input': 'fish phone', 'language': 'en'}, '86 82'),
    (
      {'input': 'Lepszy wróbel w garści niż gołąb na dachu.', 'language': 'pl'},
      '5900 8495 8 740 20 759 2 1',
    ),
    (
      {
        'input': "Où est les Champs-Élysées, s'il vous plaît ?",
        'language': 'fr',
        'capitalized_only': true,
      },
      '6390 500',
    ),
    (
      {'input': 'abcd DEFG 1234 Sträußchen', 'capitalized_only': true},
      '187 014062',
    ),
  ],
  'punycode': [
    ({'mode': 'encode', 'input': 'www.müller.de'}, 'www.xn--mller-kva.de'),
    ({'mode': 'encode', 'input': 'ドメイン名例'}, 'xn--eckwd4c7cu47r2wf'),
    ({'mode': 'encode', 'input': 'test'}, 'test'),
    ({'mode': 'decode', 'input': 'WWW.XN--mller-kva.de'}, 'WWW.müller.de'),
    ({'mode': 'decode', 'input': 'xn--eckwd4c7cu47r2wf'}, 'ドメイン名例'),
  ],
  'gade': [
    ({'input': 'd'}, 'A4 B0 C1 D2 E3 F5 G6 H7 I8 J9'),
    ({'input': 'd', 'letter_values': false}, 'A0 B1 C2 D3 E4 F5 G6 H7 I8 J9'),
    (
      {'input': '05086 30', 'type': 'edag'},
      'A8 B6 C5 D3 E0 F0 G0 H9 I7 J4 K2 L1',
    ),
    (
      {'input': '72276 83', 'type': 'lowe'},
      'A2 B2 C6 D8 E0 F4 G3 H7 I7 J1 K5 L9',
    ),
    (
      {'input': '72478 37 39', 'type': 'ewol'},
      'A9 B7 C7 D7 E3 F3 G5 H1 I8 J4 K2 L6 M0',
    ),
  ],
  'gccode': [
    ({'mode': 'decode', 'input': ''}, ''),
    ({'mode': 'decode', 'input': 'GCFFFF'}, '65535'),
    ({'mode': 'decode', 'input': 'GCG000'}, '65536'),
    ({'mode': 'decode', 'input': '  gc85p95 '}, '7147429'),
    ({'mode': 'decode', 'input': 'GCGCGCGC'}, '469226244'),
    ({'mode': 'encode', 'input': '119'}, 'GC77'),
    ({'mode': 'encode', 'input': '65536'}, 'GCG000'),
    ({'mode': 'encode', 'input': '156997'}, 'GCK25B'),
  ],
  'enclosedareas': [
    ({'input': 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜß 0123456789'}, '10 6'),
    ({'input': '0123456789', 'closed_four': false}, '5'),
    ({'input': '._*&%><'}, '4'),
    ({'input': 'AB 2355712317° 2309.16', 'only_digits': true}, '0 2 1'),
    ({'input': 'ő ế Œ'}, '1 1 1'),
  ],
  'pokemon_code': [
    ({'mode': 'encode', 'input': 'cache nörd 5'}, 'FLAPIFLAKASA TUSAMSAKLALU '),
    ({'mode': 'decode', 'input': 'x sa sew'}, '□ E □'),
    ({'mode': 'decode', 'input': 'Regsammansasonsamtu'}, 'POKEMON'),
    ({'mode': 'decode', 'input': 'kasam sasame samas'}, 'HO EEF OV'),
  ],
};

void main() {
  for (final MapEntry(key: tool, value: cases) in _cases.entries) {
    for (final (values, expected) in cases) {
      test('$tool $values', () async {
        expect(
          (await _run(
            tool,
            {'seed': 1, ...values}..removeWhere(
              (key, _) =>
                  key == 'seed' &&
                  (tool != 'navajo' || values['mode'] != 'encode'),
            ),
          )).first,
          expected,
        );
      });
    }
  }

  test('Navajo: jeder Begriff kommt zurück', () {
    for (final (term, code) in navajoDictionary) {
      final encoded = encodeNavajo(term, words: true, seed: 1);
      final decoded = decodeNavajo(encoded, words: true);
      expect(
        [decoded.text, ...?decoded.ambiguous[encoded]],
        contains(term),
        reason: '$term → $encoded, Liste $code',
      );
    }
  });

  test('Navajo: Buchstaben kommen mit jeder Startzahl zurück', () {
    final letters = navajoAlphabet.keys.join();
    final seen = <String>{};
    for (var seed = 0; seed < 50; seed++) {
      final encoded = encodeNavajo('$letters. X', words: false, seed: seed);
      seen.addAll(encoded.split(' '));
      expect(decodeNavajo(encoded, words: false).text, '$letters. X');
    }
    expect(seen, containsAll(navajoAlphabet.values.expand((codes) => codes)));
  });

  test('Navajo nennt Wörter mit mehreren Bedeutungen', () async {
    expect(
      await _run('navajo', {
        'mode': 'decode',
        'source': 'dictionary',
        'input': 'IL-DAY CHA',
      }),
      ['ARRIVE H', 'IL-DAY = ARRIVE / REACH\nCHA = H / MINE SWEEPER'],
    );
  });

  test('Navajo-Liste', () async {
    final letters =
        await runOk('navajolist', {'source': 'alphabet'}) as TableOutput;
    final words =
        await runOk('navajolist', {'source': 'dictionary'}) as TableOutput;
    expect(letters.rows.first, ['A', 'WOL-LA-CHEE']);
    expect((letters.rows.length, words.rows.length), (64, 614));
  });

  group('Schiffe versenken', () {
    const hello =
        '# # #\n'
        '#   #\n'
        '### #\n'
        '# # #\n'
        '# # #';

    for (final coordinates in ['numbers', 'letters']) {
      test('Zeichnung hin und zurück, $coordinates', () async {
        final encoded = await _run('battleship', {
          'mode': 'encode',
          'coordinates': coordinates,
          'source': 'drawing',
          'input': hello,
        });
        expect(
          encoded.single,
          startsWith(coordinates == 'numbers' ? '1,1 3,1 5,1' : 'A1 C1 E1'),
        );
        expect(
          await _run('battleship', {
            'mode': 'decode',
            'coordinates': coordinates,
            'input': encoded.single,
          }),
          ['5 × 5', hello],
        );
      });
    }

    test('Text wird aus Punkten gezeichnet', () async {
      final encoded = await _run('battleship', {
        'mode': 'encode',
        'input': 'I é',
      });
      expect(encoded.single, startsWith('3,1 4,1 5,1 4,2 4,3 16,3 17,3'));
    });

    test('Spalten wie in einer Tabelle', () async {
      for (final (column, name) in [(26, 'Z'), (52, 'AZ'), (703, 'AAA')]) {
        expect(
          await _run('battleship', {
            'mode': 'encode',
            'coordinates': 'letters',
            'source': 'drawing',
            'input': '${' ' * (column - 1)}#',
          }),
          ['${name}1'],
        );
      }
    });

    test('Mit 0 beginnt die Zählung bei 0', () async {
      expect(
        (await _run('battleship', {
          'mode': 'decode',
          'input': '1,0 0,1 2 , 1; 1,2',
        })).last,
        ' # \n# #\n # ',
      );
    });

    test('Punkte nebeneinander sind ein Rechteck', () async {
      final output = await runOk('battleship', {
        'mode': 'decode',
        'input': '1,1 2,1 4,1',
      }) as SectionsOutput;
      final scene = (output.sections.first.output as SceneOutput).scenes.single;
      expect((scene.width, scene.height, scene.shapes.length), (6, 3, 2));
    });
  });

  test('Fehler', () async {
    for (final (tool, values, code) in [
      ('battleship', {'mode': 'decode', 'input': '1,1 2'}, 'pair'),
      ('battleship', {'mode': 'decode', 'input': '1,1000'}, 'size'),
      (
        'battleship',
        {'mode': 'decode', 'coordinates': 'letters', 'input': 'AAAAAAAAAAAA1'},
        'size',
      ),
      ('battleship', {'mode': 'encode', 'input': 'a@b'}, 'char'),
      ('punycode', {'mode': 'decode', 'input': 'a.xn--cd0c'}, 'invalid'),
      ('punycode', {'mode': 'decode', 'input': 'xn--9999999999'}, 'invalid'),
      ('punycode', {'mode': 'decode', 'input': 'xn--ab!'}, 'invalid'),
      ('gccode', {'mode': 'decode', 'input': 'GCFFFG'}, 'code'),
      ('gccode', {'mode': 'decode', 'input': 'GCILOSU'}, 'code'),
      ('gccode', {'mode': 'decode', 'input': 'GC'}, 'code'),
      ('gccode', {'mode': 'decode', 'input': 'GC85P9599999999999999'}, 'code'),
      ('gccode', {'mode': 'encode', 'input': '-1'}, 'id'),
    ]) {
      final error = await runErr(tool, values);
      expect(error.code, 'error_${tool}_$code', reason: '$values');
    }
  });

  test(
    'Gade: höchstens 26 Buchstaben, sortiert bleiben alle Ziffern',
    () async {
      final result = await _run('gade', {'input': '1' * 40});
      expect(result.first, endsWith('Z1'));
      expect(result.last, '${'1' * 40}023456789');
    },
  );

  test('Gade: Formel und Übergabe an den Formelrechner', () async {
    const values = {
      'input': '05086 30',
      'type': 'gade',
      'formula': 'N 52° [A+D].[de*F]',
    };
    // 0 0 0 3 5 6 8 1 2 4 7 9 für A bis L
    expect((await _run('gade', values)).first, 'N 52° 3.210');
    final entry = toolEntries.firstWhere((entry) => entry.id == 'gade');
    final [action] = entry.openActionsFor(
      values,
      await runOk('gade', values),
      catalogs: catalogs,
    );
    expect(action.toolId, 'formulasolver');
    final group = readFormulaGroup(jsonDecode('${action.values['input']}'))!;
    expect(group.formulas.single.text, values['formula']);
    expect(group.values, hasLength(12));
    expect(group.values.last, (name: 'L', text: '9', range: false));
    expect(writeFormulaGroup(group), jsonDecode('${action.values['input']}'));
    final solved = await runOk('formulasolver', action.values);
    expect(solved.copy, contains('N 52° 3.210'));
  });

  test('Pokémon-Code: alle Gruppen aus drei Buchstaben', () async {
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    final text = [
      for (final a in letters.split(''))
        for (final b in letters.split(''))
          for (final c in letters.split('')) '$a$b$c',
    ].join(' ');
    final code = await _run('pokemon_code', {'mode': 'encode', 'input': text});
    expect(
      await _run('pokemon_code', {'mode': 'decode', 'input': code.single}),
      [text.toUpperCase()],
    );
  });
}
