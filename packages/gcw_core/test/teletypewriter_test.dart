// Fernschreiber. Die Sollwerte stammen aus den Tests der alten App; der
// Kommentar nennt, wo sie falsch waren.
import 'package:gcw_core/domain/teletypewriter/codes.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/teletypewriter/definition.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> convert(
  String member,
  String input, {
  bool decode = false,
  bool binary = false,
}) async {
  final output = await runOk('teletypewriter', {
    'member': member,
    'input': input,
    'mode': decode ? 'decode' : 'encode',
    'base': binary ? 'binary' : 'decimal',
  });
  return (output as TextOutput).value;
}

int ones(int value) => value.toRadixString(2).replaceAll('0', '').length;

void main() {
  const encoded = [
    ('baudot_1888', 'a b C1', '1 12 13'),
    ('baudot', 'a b C', '4 16 9 16 13'),
    ('baudot', '1 2 3', '8 4 8 2 8 1'),
    ('baudot', 'DL', '15 30'), // Alte App: beide 30.
    ('ita1_uk', 'A 1', '1 8 1'),
    ('ita1_uk', '36¹', '8 4 9 11'), // Alte App: 6 und 12.
    ('ita1_eu', 'YJ', '4 9'), // Alte App: 6 und 12.
    ('ita1_1926', 'É', '3'),
    ('ita1_eu', 'ÉE', '3 2'),
    ('ita1_1929', 'É', '2'), // Alte App: nichts.
    ('ita2', 'A B1 2', '3 4 25 27 23 4 19'),
    ('ita2', '-?AB', '27 3 25 31 3 25'),
    ('ita2', 'ÄÉ', '3 1 1'),
    ('ita2', '\r\n', '8 2'), // Alte App: vertauscht.
    ('ita2_us_tty', r'$!#&🔔', '27 9 13 20 26 5'), // Alte App: nichts.
    ('ita2_mtk2', 'AЯ1', '3 0 23 27 23'), // Alte App: ohne Я.
    ('ita2_mtk2', 'ёчнй', '0 1 27 10 0 12 11'),
    ('ita4', 'A-1', '6 54 6 46'), // Alte App: - als 64.
    ('ia5', 'aB€', '97 66'),
    ('ccir476', '12AB', '54 46 39 90 71 114'), // Alte App: 127 statt 90.
    ('ccir476', '1 2', '54 46 92 39'), // Alte App: dazwischen umgeschaltet.
    ('zc1', 'Aa€ß', '192 224 253'), // Alte App: Abbruch beim €.
    ('z22', 'AB12', '3 25 27 23 19'),
    ('tts', 'AB12ab', '6 50 62 39 6 50'), // Alte App: 54, dann nur Ziffern.
    ('illiac', '12 AB', '27 1 2 31 20 22 19'),
    ('algol', '12 AB', '27 23 19 4 31 3 25'), // Alte App: 62 und 54.
  ];
  for (final (member, text, codes) in encoded) {
    test('$member verschlüsselt "${text.trim()}"', () async {
      expect(await convert(member, text), codes);
    });
  }

  const decoded = [
    ('baudot_1888', '1 8 12 16 13', 'A B C'),
    ('ita1_1926', '1 2 3', 'AEÉ'),
    ('ita1_uk', '8 23', '¹'),
    ('ita1_1929', '1 12 8 1 2', 'AB 12'),
    ('ita2', '0 3 32 25', 'AB'),
    ('ita2_mtk2', '3 0 23 27 23', 'AЯ1'), // Alte App: 'A-Я1'.
    ('ita3', '44 50 82 56 76', 'A2B'),
    ('ccir476', '71 54 46 90 114', 'A1B'),
    ('tts', '6 62 6 39 54 50', 'Aa2B'),
    ('algol', '27 28 30 11', '.=;'),
  ];
  for (final (member, codes, text) in decoded) {
    test('$member entschlüsselt $codes', () async {
      expect(await convert(member, codes, decode: true), text);
    });
  }

  test('binär in der Breite des Codes', () async {
    expect(await convert('ita2', 'AB', binary: true), '00011 11001');
    expect(await convert('zc1', 'A', binary: true), '11000000');
    expect(
      await convert('ita3', '0101100, 1001100', decode: true, binary: true),
      'AB',
    );
    expect(await convert('ita2', '', binary: true), '');
  });

  test('riesige Zahlen fallen weg', () async {
    expect(await convert('ita2', '3 ${'9' * 40}', decode: true), 'A');
  });

  test('Prüfbits: ITA-3 hat drei Einsen, CCIR 476 vier', () {
    for (final (name, count) in [('ita3', 3), ('ccir476', 4)]) {
      final code = teletypewriterCodes[name]!;
      for (final value in [
        ...code.letters.values,
        ...code.figures.values,
        code.toLetters!,
        code.toFigures!,
      ]) {
        expect(ones(value), count, reason: '$name $value');
      }
    }
  });

  for (final MapEntry(key: name, value: code) in teletypewriterCodes.entries) {
    test('$name: Codes passen in ${code.bits} Bit und sind eindeutig', () {
      final shifts = {code.toLetters, code.toFigures, code.toCyrillic}
        ..remove(null);
      for (final page in [code.letters, code.figures, code.cyrillic]) {
        expect(page.values.where((v) => v >> code.bits != 0), isEmpty);
        expect(page.values.where(shifts.contains), isEmpty);
        // Nur bei Murray liegen zwei Zeichen auf einem Code.
        final free = page.length - page.values.toSet().length;
        expect(free, name == 'murray' && page == code.figures ? 1 : 0);
      }
    });
  }

  test('alte IDs führen zu ihrem Code', () {
    for (final (id, member) in [
      ('ccitt', 'ita1_1929'),
      ('CCITT2_ccitt_2', 'ita2'),
      ('ccitt_other', 'illiac'),
      ('zc1', 'zc1'),
    ]) {
      final alias = teletypewriterDefinition.aliases.singleWhere(
        (a) => a.id == id,
      );
      expect(alias.values, {'member': member}, reason: id);
    }
  });
}
