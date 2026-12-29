import 'dart:math';

import 'package:gcw_core/domain/braille/braille_language.dart';
import 'package:gcw_core/domain/braille/euro_braille.dart';
import 'package:gcw_core/domain/braille/fakoo.dart';
import 'package:gcw_core/domain/braille/six_dots.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

String _text(ToolOutput output, [String label = 'result']) =>
    ((output as SectionsOutput).sections
                .firstWhere((s) => s.labelKey == label)
                .output
            as TextOutput)
        .value;

String _write(String text, BrailleLanguage language) => encodeBraille(
  text,
  language,
).map((cell) => cell.isEmpty ? '-' : cell).join(' ');

String _read(String cells, BrailleLanguage language) => decodeBraille([
  for (final cell in cells.split(' ')) cell == '-' ? '' : cell,
], language);

void main() {
  group('Deutsch', () {
    for (final (text, cells) in const [
      ('die', '145 346'),
      ('Schule', '46 156 136 123 15'),
      ('Häuser', '46 125 34 234 15 1235'),
      ('fest', '124 15 23456'),
      ('GCa', '45 1245 46 14 1'),
      ('AB-c', '45 1 45 12 36 6 14'),
      ('N 49 12.345', '45 1345 - 3456 145 24 - 3456 1 12 3 14 145 15'),
      ('3a', '3456 14 6 1'),
      ('5k', '3456 15 13'),
      ('1,b', '3456 1 2 6 12'),
      ('(x)', '2356 1346 2356'),
      ('[x]', '6 2356 1346 6 2356'),
      ('50 %', '3456 15 245 - 3456 245 356'),
      ('2 × 3 ÷ 4', '3456 12 - 4 236 - 3456 14 - 4 25 - 3456 145'),
      ('*x', '6 35 1346'),
      ('§ 5', '346 - 3456 15'),
      ("geht's", "1245 15 125 2345 6 234"),
      ('a/b', '1 5 2 12'),
    ]) {
      test(text, () {
        expect(_write(text, germanBraille), cells);
        expect(_read(cells, germanBraille), text);
      });
    }

    test('gerade Anführungszeichen', () {
      final cells = _write('"ja"', germanBraille);
      expect(cells, '236 245 1 356');
      expect(_read(cells, germanBraille), '„ja“');
    });

    test('Großbuchstaben bis zum Ende des Worts und einer Passage', () {
      expect(_read('45 1245 14 - 1', germanBraille), 'GC a');
      expect(_read('45 45 1 - 12 6 3 - 14', germanBraille), 'A B c');
    });

    test('Schreibweisen der alten App', () {
      expect(_read('4 35', germanBraille), '*');
      expect(_read('4 25 25', germanBraille), '÷');
      expect(_read('4 346', germanBraille), '^');
    });
  });

  group('Englisch', () {
    for (final (text, cells) in const [
      ('school', '234 16 135 135 123'),
      ('add', '1 145 145'),
      ('The king', '6 2346 - 13 346'),
      ('bread', '12 1235 2 145'),
      ('yes, stop!', '13456 15 234 2 - 34 135 1234 235'),
      ('car', '14 345'),
      ('1a', '3456 1 56 1'),
      ('1.5 km', '3456 1 256 15 - 13 134'),
      (r'a\b', '1 456 16 12'),
      ('{x} [y]', '456 126 1346 456 345 - 46 126 13456 46 345'),
      ('«x»', '456 236 1346 456 356'),
      ('§', '45 234'),
      ('“no”', '45 236 1345 135 45 356'),
    ]) {
      test(text, () {
        expect(_write(text, englishBraille), cells);
        expect(_read(cells, englishBraille), text);
      });
    }

    test('ea, bb, cc, ff, gg nur zwischen Buchstaben', () {
      expect(
        _write('ebb eat egg', englishBraille),
        '15 12 12 - 15 1 2345 - 15 1245 1245',
      );
      expect(_write('rabbit', englishBraille), '1235 1 23 24 2345');
      expect(_read('1235 1 23 24 2345 23 - 1', englishBraille), 'rabbit; a');
    });

    test('Großschreibung', () {
      expect(_read('6 6 1245 14 - 1', englishBraille), 'GC a');
      expect(_read('6 6 1245 14 6 3 1', englishBraille), 'GCa');
      expect(_read('6 6 6 1 - 12 6 3 - 14', englishBraille), 'A B c');
    });
  });

  group('Französisch', () {
    for (final (text, cells) in const [
      ('Où', '46 135 23456'),
      ('«été»', '2356 123456 2345 123456 2356'),
      ('1+2', '3456 1 6 235 126'),
      ('3 × 4', '3456 14 - 6 35 - 3456 145'),
      ('a<b>c', '1 5 126 12 5 345 14'),
      ('{a}', '6 6 236 1 356 3 3'),
      ('[x]', '45 236 1346 356 12'),
      ('§ &', '5 1234 - 5 123456'),
      ('5 ‰', '3456 15 - 5 346 346'),
      ('2b', '3456 12 56 12'),
    ]) {
      test(text, () {
        expect(_write(text, frenchBraille), cells);
        expect(_read(cells, frenchBraille), text);
      });
    }

    test('Notation Antoine', () {
      expect(_read('6 16 3456 235 246 2356 16 246', frenchBraille), '10+9=19');
      expect(_read('6 16 256 156 56 126 - 126', frenchBraille), '1.5ê ê');
    });
  });

  test('Zufällige Texte kommen unverändert zurück', () {
    final random = Random(1);
    const common = 'abcdefghijklmnopqrstuvwxyz0123456789ABCXYZ -';
    for (final (language, more) in const [
      (germanBraille, r'äöüß(@°_&/|\%‰+=<>^÷×„'),
      (englishBraille, r'§@°&|"%_\#~[]{}()«»‘’+=<>^*÷×'),
      (frenchBraille, r'àâçèéêëîïôœùûü§°%_\#~<>*/&@'),
    ]) {
      final chars = '$common$common$more';
      for (var i = 0; i < 20000; i++) {
        final text = [
          for (var n = 1 + random.nextInt(10); n > 0; n--)
            chars[random.nextInt(chars.length)],
        ].join();
        // Mehrdeutig: Klammern wechseln sich ab, `ie` allein sieht aus wie `§`.
        if (language == germanBraille &&
            ('('.allMatches(text).length > 1 || text.contains('ie'))) {
          continue;
        }
        expect(
          decodeBraille(encodeBraille(text, language), language),
          text,
          reason: _write(text, language),
        );
      }
    }
  });

  test('Lesen bricht bei keiner Folge von Zellen ab', () {
    final random = Random(2);
    for (var i = 0; i < 30000; i++) {
      final cells = [
        for (var n = random.nextInt(9); n > 0; n--)
          [
            for (var dot = 1; dot < 7; dot++)
              if (random.nextInt(3) == 0) '$dot',
          ].join(),
      ];
      for (final language in [germanBraille, englishBraille, frenchBraille]) {
        decodeBraille(cells, language);
      }
    }
  });

  group('Tool', () {
    test('einfach', () async {
      final read = await runOk('braille', {
        'mode': 'decode',
        'segments': '125 3456 145 - 1234',
      });
      expect(_text(read), 'H4 P');
      expect(_text(read, 'braille.only_letters'), 'H□D P');
      expect(_text(read, 'braille.only_digits'), '8□4 □');
      final written = await runOk('braille', {'input': 'Test 1'});
      expect(_text(written, 'braille.dots'), '2345 15 234 2345 - 1');
    });

    test('Punktnummern in anderer Schreibweise', () async {
      for (final segments in ['541 0 1', '1-4-5 0 1', '1,4,5 - 1']) {
        final output = await runOk('braille', {
          'mode': 'decode',
          'language': 'german',
          'segments': segments,
        });
        expect(_text(output), 'd a');
      }
      final error = await runErr('braille', {
        'mode': 'decode',
        'segments': '1 17',
      });
      expect(error.code, 'error_display_code');
      expect(error.fields['sign'], '17');
    });

    test('Computerbraille', () async {
      final written = await runOk('braille', {
        'language': 'euro',
        'input': 'Ave 1€',
      });
      expect(_text(written, 'braille.dots'), '17 1236 15 - 16 457');
      final read = await runOk('braille', {
        'mode': 'decode',
        'language': 'euro',
        'segments': '17 1236 15 - 16 457',
      });
      expect(_text(read), 'Ave 1€');
    });

    test('Fakoo', () async {
      final written = await runOk('braille', {
        'language': 'fakoo',
        'input': 'Aß 😀',
      });
      expect(_text(written, 'braille.dots'), '234589 345678 - 135789');
      final read = await runOk('braille', {
        'mode': 'decode',
        'language': 'fakoo',
        'segments': '234589 345678 - 135789',
      });
      expect(_text(read), 'Aß 😀');
    });
  });

  test('Jedes Zeichen mit acht oder neun Punkten ist eindeutig', () {
    for (final (code, dots, count) in [
      (euroBraille, 8, 256),
      (fakoo, 9, 164),
    ]) {
      var known = 0;
      for (var bits = 0; bits < 1 << dots; bits++) {
        final texts = code.textsOf([
          for (var dot = 0; dot < dots; dot++)
            if (bits >> dot & 1 == 1) '${dot + 1}',
        ]);
        if (texts.isNotEmpty) known++;
        expect(texts.length, lessThan(texts.contains('ß') ? 3 : 2));
      }
      expect(known, count);
    }
  });
}
