// Klaviertasten und Gitarrengriffe, verglichen mit der alten App.
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/guitarstrings/logic/tabs.dart';
import 'package:gcw_core/domain/music/piano_keys.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<Map<String, String>> details(
  String by,
  String value, [
  String c = 'c4',
]) async {
  final output = await runOk('piano', {
    'by': by,
    'value': value,
    'middle_c': c,
  });
  return {
    for (final [key, text] in (output as TableOutput).rows)
      key.replaceFirst('piano.', ''): text,
  };
}

void main() {
  group('Klavier', () {
    test('Tasten', () {
      expect(pianoKeys, hasLength(108));
      expect(pianoKeys.first.number, '89 (-8)');
      expect(pianoKeys.last.number, '108 (99)');
      expect(pianoKeys.where((k) => k.isWhite), hasLength(63));
    });

    test('Einzelheiten', () async {
      expect(await details('number', '40'), {
        'number': '40',
        'color': 'piano.color_white',
        'by_frequency': '261.62557',
        'by_scientific': 'C4',
        'by_helmholtz': 'c′',
        'by_german': 'c1',
        'by_italian': 'Do3',
        'by_midi': '60',
        'octave': 'piano.octave_4',
        'nickname': 'Middle C',
      });
      final black = await details('number', '92 (-5)');
      expect(black['number'], '92 (-5)');
      expect(black['by_helmholtz'], 'D♯͵͵/E♭͵͵');
      expect(black['by_german'], 'Dis2/Es2');
      expect(black['by_italian'], 'Re♯-1/Mi♭-1');
      expect(black['by_midi'], '15');
      expect(black, isNot(contains('nickname')));
    });

    test('Suche', () async {
      for (final (by, value) in [
        ('frequency', '440'),
        ('frequency', '441,5'),
        ('scientific', 'a4'),
        ('helmholtz', "a'"),
        ('german', 'a1'),
        ('italian', 'la3'),
        ('midi', '69'),
      ]) {
        expect(
          (await details(by, value))['number'],
          '49',
          reason: '$by $value',
        );
      }
      expect((await details('scientific', 'a#4'))['number'], '50');
      expect((await details('german', 'A'))['number'], '25');
      expect((await details('german', 'a'))['number'], '37');
      expect((await details('midi', '60', 'c3'))['by_scientific'], 'C3');
      expect((await details('midi', '60', 'c5'))['by_scientific'], 'C5');
      expect(
        (await runErr('piano', {'by': 'frequency', 'value': '5'})).code,
        'error_piano_key',
      );
      expect(
        (await runErr('piano', {'by': 'german', 'value': 'x'})).code,
        'error_piano_key',
      );
    });

    test('Listen', () async {
      final all = await runOk('piano', {}) as TableOutput;
      expect(all.rows, hasLength(108));
      expect(all.rows[9], ['1', 'A0', '27.50000']);
      final black = await runOk('piano', {
        'color': 'black',
        'by': 'midi',
        'middle_c': 'c3',
      }) as TableOutput;
      expect(black.rows, hasLength(45));
      expect(black.rows.last, ['107 (98)', '', '7458.62018']);
      // 89 ist die Nummer der tiefsten Taste und die Lage einer hohen.
      expect(
        (await runOk('piano', {'value': '89'}) as TableOutput).rows,
        hasLength(2),
      );
    });
  });

  group('MIDI', () {
    Future<List<List<String>>> find(String show, [String search = '*']) async {
      final output = await runOk('midi', {'show': show, 'search': search});
      final shown = output is SectionsOutput
          ? output.sections.first.output
          : output;
      return (shown as TableOutput).rows;
    }

    test('Noten', () async {
      expect(await find('notes'), hasLength(128));
      expect((await find('notes')).last, ['127', 'G9', 'g6']);
      expect(await find('notes', '60'), [
        ['midi.number', '60'],
        ['midi.color', 'midi.color_white'],
        ['midi.frequency', '261.62557'],
        ['midi.scientific', 'C4'],
        ['midi.helmholtz', 'c′'],
        ['midi.german', 'c1'],
        ['midi.italian', 'Do3'],
        ['midi.piano', '40'],
        ['midi.keyboard', '25'],
      ]);
      expect((await find('notes', 'a#4')).first, ['midi.number', '70']);
      expect((await find('notes', 'cis1')).first, ['midi.number', '61']);
      // C2 heißt international und auf Deutsch ein anderer Ton.
      expect(await find('notes', 'C2'), [
        ['12', 'C0', 'C2'],
        ['36', 'C2', 'C'],
      ]);
      // Diese Zeilen waren in der alten App falsch.
      expect(
        await find('notes', '124'),
        contains(equals(['midi.german', 'e6'])),
      );
      expect(
        await find('notes', '103'),
        contains(equals(['midi.piano', '83'])),
      );
    });

    test('Eine einzelne Note ist zu hören', () async {
      for (final note in ['0', '60', '127']) {
        final output = await runOk('midi', {'show': 'notes', 'search': note});
        final sound = (output as SectionsOutput).sections.last.output;
        expect((sound as BinaryOutput).name, 'note$note.wav');
        expect(sound.bytes, hasLength(44 + 2 * 44100 * 3 ~/ 2));
      }
    });

    test('Klänge', () async {
      expect(await find('instruments'), hasLength(128));
      expect(await find('percussion'), hasLength(47));
      expect(await find('instruments', '57'), [
        ['57', 'Trumpet'],
      ]);
      expect((await find('percussion', 'cymbal')).first, [
        '49',
        'Crash Cymbal 1',
      ]);
      expect(
        (await runErr('midi', {'search': 'xyz'})).code,
        'error_midi_nothing',
      );
    });
  });

  group('Gitarre', () {
    test('alle Griffe eines Tons', () {
      expect(fretsOf(9), hasLength(7));
      for (var tone = 0; tone < 12; tone++) {
        for (final fret in fretsOf(tone)) {
          expect(toneOf(fret), tone);
          expect(fret.fret, inInclusiveRange(0, lastFret));
        }
      }
    });

    test('hin und zurück', () async {
      for (final seed in [1, 2, 3]) {
        final output = await runOk('guitarstrings', {
          'input': 'Bach fegt',
          'seed': seed,
          'mode': 'encode',
        }) as SectionsOutput;
        final tabs = (output.sections[0].output as TextOutput).value;
        expect(tabs.split('\n\n'), hasLength(2));
        expect(tabs.split('\n').every((line) => line.length <= 21), isTrue);
        expect((output.sections[1].output as TextOutput).value, 't');
        final back = await runOk('guitarstrings', {
          'input': tabs,
          'mode': 'decode',
        });
        expect(
          [
            for (final s in (back as SectionsOutput).sections)
              (s.output as TextOutput).value,
          ],
          ['H A C H F E G', 'B A C B F E G'],
        );
      }
    });

    test('Griffe als Zahlen', () async {
      final output = await runOk('guitarstrings', {
        'input': '6-0, 5-1 2-1',
        'mode': 'decode',
      }) as SectionsOutput;
      expect((output.sections[0].output as TextOutput).value, 'E Ais C');
      expect((output.sections[1].output as TextOutput).value, 'E A♯ C');
    });

    test('Tabulaturen aus dem Netz', () {
      expect(
        readTabs(
          'e|--0--3-|\nB|--1----|\nG|--0----|\nD|--2----|\nA|--3----|\nE|-------|',
        ),
        [
          (string: 5, fret: 3),
          (string: 4, fret: 2),
          (string: 3, fret: 0),
          (string: 2, fret: 1),
          (string: 1, fret: 0),
          (string: 1, fret: 3),
        ],
      );
    });

    test('Fehler', () async {
      expect(
        (await runErr('guitarstrings', {
          'input': 'xyz',
          'seed': 1,
          'mode': 'encode',
        })).code,
        'error_guitarstrings_letters',
      );
      for (final input in ['7-1', '1-25', 'abc', 'e|--0--\nB|--1--']) {
        expect(
          (await runErr('guitarstrings', {
            'input': input,
            'mode': 'decode',
          })).code,
          'error_guitarstrings_tabs',
          reason: input,
        );
      }
    });
  });
}
