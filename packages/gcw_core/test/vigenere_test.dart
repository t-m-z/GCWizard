// Vigenère und Autokey. Die Tabelle stammt aus den Tests der alten App.
import 'package:gcw_core/domain/text/text.dart';
import 'package:gcw_core/domain/vigenere/vigenere.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/vigenere/alphabets.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Klartext, Schlüssel, Variante, Wert von A, Alphabet, Geheimtext.
const _cases = [
  ('ABC', 'MNO', VigenereVariant.repeat, 0, null, 'MOQ'),
  ('ABCDEF', 'MN', VigenereVariant.repeat, 0, null, 'MOOQQS'),
  ('ABCDEF', 'MN', VigenereVariant.autokey, 0, null, 'MOCEGI'),
  ('Abc', 'mnO', VigenereVariant.repeat, 0, null, 'Moq'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, 0, null, 'MoOQqS'),
  ('ABcdeF', 'mn', VigenereVariant.autokey, 0, null, 'MOcegI'),
  ('Ab12c', 'mnO', VigenereVariant.repeat, 0, null, 'Mo12q'),
  (' A%67bC DeF_', 'MN', VigenereVariant.repeat, 0, null, ' M%67oO QqS_'),
  ('A Bcd23eF', 'mn', VigenereVariant.autokey, 0, null, 'M Oce23gI'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, 1, null, 'NpPRrT'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, 13, null, 'ZbBDdF'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, 26, null, 'MoOQqS'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, 27, null, 'NpPRrT'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, 52, null, 'MoOQqS'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, -1, null, 'LnNPpR'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, -13, null, 'ZbBDdF'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, -26, null, 'MoOQqS'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, -27, null, 'LnNPpR'),
  ('AbCDeF', 'MN', VigenereVariant.repeat, -52, null, 'MoOQqS'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, 1, null, 'NpDFhJ'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, 13, null, 'ZbPRtV'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, 26, null, 'MoCEgI'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, 27, null, 'NpDFhJ'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, 52, null, 'MoCEgI'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, -1, null, 'LnBDfH'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, -13, null, 'ZbPRtV'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, -26, null, 'MoCEgI'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, -27, null, 'LnBDfH'),
  ('AbCDeF', 'mn', VigenereVariant.autokey, -52, null, 'MoCEgI'),
  (
    'Wie ich sehe hast du das Rätsel gelöst. Du wirst jetzt sicherlich die Koordinaten lesen wollen, keine Sorge, dass wirst du. Aber zunächst ',
    'beteigeuze',
    VigenereVariant.repeatAll,
    0,
    null,
    'Xmx qil riii liyx cy htw Xänrim zitöwn. Ey aqxwn nfxsx ymwgispbgp hcd Lshvlorusio eiakr vsmpxr, oyhrf Lszmi, hbwl eovms ey. Ihil dvrägpyx ',
  ),
  ('AbCDeF', '12 13', VigenereVariant.repeatAll, 1, null, 'MoOQqS'),
  ('AbCDeF', '12    13', VigenereVariant.repeatAll, 13, null, 'MoOQqS'),
  ('AbCDeF', '12 ,13', VigenereVariant.autokey, 1, null, 'MoDFhJ'),
  ('AbCDeF', '12, -13', VigenereVariant.autokey, 13, null, 'MoPRtV'),
  ('Unter', '1 17 24 16 0', VigenereVariant.repeatAll, 13, null, 'Verur'),
  ('AbcxyZ', '1 2,3,,,4 5; 6', VigenereVariant.repeatAll, 1, null, 'BdfbdF'),
  (
    'ABC',
    'MNO',
    VigenereVariant.repeat,
    0,
    'ZYXWVUTSRQPONMLKJIHGFEDCBA',
    'NPR',
  ),
  (
    'ABC',
    'MNO',
    VigenereVariant.repeat,
    0,
    'QWERTZUIOPASDFGHJKLYXCVBNM',
    'PCR',
  ),
  ('ß', 'ß', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜß', 'ü'),
  ('ß', '29', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜß', 'ü'),
  ('ß', 'ẞ', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜß', 'ü'),
  ('ẞ', 'ß', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜß', 'Ü'),
  ('ẞ', 'ẞ', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜß', 'Ü'),
  ('ẞ', 'ẞ', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ', 'Ü'),
  ('ß', 'ß', VigenereVariant.repeat, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ', 'ü'),
  ('ß', 'ß', VigenereVariant.repeat, 1, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ', 'ß'),
  ('ß', 'ß', VigenereVariant.repeat, -1, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ', 'ö'),
  ('ß', 'ß', VigenereVariant.repeat, 52, 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ', 'u'),
  (
    'ß',
    'ß',
    VigenereVariant.repeat,
    -52,
    'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ',
    'g',
  ),
  (
    'Außer Spesen nicht gewährt',
    'Xvxcß',
    VigenereVariant.autokey,
    -2,
    'ZYXWVUTSRQPONMLKJIHGFEDCBAÄÖÜẞ',
    'Asßnu Zmhäöi ftüsj ßtbndaa',
  ),
  (
    'Außer Spesen nicht gewährt',
    'Xvxcß',
    VigenereVariant.repeat,
    -2,
    'ZYXWVUTSRQPONMLKJIHGFEDCBAÄÖÜẞ',
    'Asßnu Sneühn lilkt eebchpt',
  ),
  (
    'Außer Spesen nicht gewährt',
    '0 2 0, 21 27',
    VigenereVariant.repeat,
    -2,
    'ZYXWVUTSRQPONMLKJIHGFEDCBAÄÖÜẞ',
    'Asßnu Sneühn lilkt eebchpt',
  ),
  (
    'Außer Spesen nicht gewährt',
    '0 2 0, 21 27',
    VigenereVariant.autokey,
    -2,
    'ZYXWVUTSRQPONMLKJIHGFEDCBAÄÖÜẞ',
    'Asßnu Zmhäöi ftüsj ßtbndaa',
  ),
  ('ABC', 'abc', VigenereVariant.repeat, -2, 'abcd', 'CAC'),
  (
    'WIEICHSEHEHASTDUDASRTSELGELSTDUWIRSTJETZTSICHERLICHDIEKOORDINATENLESENWOLLENKEINESORGEDASSWIRSTDUABERZUNCHST',
    'beteigeuze',
    VigenereVariant.autokey,
    0,
    null,
    'XMXMKNWYGIDIWBFBVEZVASWEJYOSLUNOMCYXUWMCNOQTZXAPBBAVQGRSFCLKUDBIXZSJHVJOEPRYOWMAAGZCKRNEAFAAFJZHXATWNHLFVKMT',
  ),
];

String _crypt(
  String input,
  String key,
  VigenereVariant variant, {
  int firstValue = 0,
  String letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
  bool decrypt = false,
}) => vigenere(
  input,
  vigenereShifts(key, letters, firstValue: firstValue),
  letters: letters,
  variant: variant,
  firstValue: firstValue,
  decrypt: decrypt,
);

Future<String> _run(Map<String, Object?> values) async =>
    (await runOk('vigenere', values) as TextOutput).value;

void main() {
  for (final (plain, key, variant, first, alphabet, cipher) in _cases) {
    test('$plain, $key, ${variant.name}, $first, $alphabet', () {
      final letters = toUpperCaseWithSZ(alphabet ?? vigenereAlphabets['az']!);
      String run(String input, {required bool decrypt}) => _crypt(
        input,
        key,
        variant,
        firstValue: first,
        letters: letters,
        decrypt: decrypt,
      );
      expect(run(plain, decrypt: false), cipher);
      expect(run(cipher, decrypt: true), plain);
    });
  }

  test('Schlüssel mit Leer- und Satzzeichen reicht bis zum Textende', () {
    final text = 'A' * 20;
    for (final variant in [VigenereVariant.repeat, VigenereVariant.repeatAll]) {
      expect(_crypt(text, 'B, C - D!', variant), 'BCDBCDBCDBCDBCDBCDBC');
    }
  });

  test('beliebig große und negative Zahlen im Schlüssel', () {
    expect(vigenereShifts('1${'0' * 30} -1 ${'0' * 40}27', _az), [
      (BigInt.from(10).pow(30) % BigInt.from(26)).toInt(),
      25,
      1,
    ]);
  });

  test('jedes Alphabet: Buchstaben einmalig, hin und zurück gleich', () {
    for (final MapEntry(key: id, value: letters) in vigenereAlphabets.entries) {
      expect(letters.split('').toSet(), hasLength(letters.length), reason: id);
      expect(toUpperCaseWithSZ(letters), letters, reason: id);
      final text = '$letters 123 ${letters.toLowerCase()}';
      for (final variant in VigenereVariant.values) {
        final cipher = _crypt(text, letters, variant, letters: letters);
        expect(
          _crypt(cipher, letters, variant, letters: letters, decrypt: true),
          text,
          reason: '$id ${variant.name}',
        );
      }
    }
  });

  group('Tool', () {
    test('Startwerte und Varianten', () async {
      expect(await _run({'input': 'ABCDE', 'key': 'DEF'}), 'DFHGI');
      expect(await _run({'input': 'ABCDE', 'key': '3,4,5'}), 'DFHGI');
      expect(
        await _run({'input': 'ABCDE', 'key': 'XY', 'variant': 'autokey'}),
        'XZCEG',
      );
      expect(
        await _run({
          'mode': 'decode',
          'input': 'XZCEG',
          'key': '23,24',
          'variant': 'autokey',
        }),
        'ABCDE',
      );
      expect(
        await _run({'input': 'AA AA', 'key': 'BCD', 'variant': 'repeat_all'}),
        'BC BC',
      );
      expect(await _run({'input': 'Straße', 'key': ' '}), 'Straße');
    });

    test('Alphabete', () async {
      expect(await _run({'input': 'zÄß', 'key': 'B', 'alphabet': 'de'}), 'äÖa');
      final custom = {
        'input': 'abba',
        'key': 'b',
        'alphabet': 'custom',
        'custom_alphabet': 'cabbac',
      };
      // Reihenfolge C, A, B: B zählt 2.
      expect(await _run(custom), 'caac');
      final missing = await runErr('vigenere', {
        ...custom,
        'custom_alphabet': '',
      });
      expect(missing.code, 'error_field_missing');
      expect(missing.fields['field'], 'custom_alphabet');
    });

    test('unbrauchbarer Schlüssel', () async {
      for (final mode in ['encode', 'decode']) {
        final error = await runErr('vigenere', {
          'mode': mode,
          'input': 'ABC',
          'key': '?!',
          'variant': 'autokey',
        });
        expect(error.code, 'error_vigenere_key');
      }
    });

    test('Autokey war ein eigenes Tool', () {
      for (final id in ['autokey', 'Autokey_autokey']) {
        final target = resolveTool(toolDefinitions, id)!;
        expect(target.tool.id, 'vigenere');
        expect(target.values, {'variant': 'autokey'});
      }
    });
  });
}

const _az = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
