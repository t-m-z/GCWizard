// Base16, 32, 58, 85, 91 und 122. Die Werte stammen aus der alten App und aus
// den Normen (RFC 4648, Adobe ASCII85, basE91).
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:gcw_core/domain/base/base.dart';
import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import 'support/run_tool.dart';

void main() {
  Future<String?> run(String member, String mode, String input) async =>
      (await runOk('base', {
        'member': member,
        'mode': mode,
        'input': input,
      })).copy;

  for (final (member, plain, code) in const [
    ('base16', '', ''),
    ('base16', 'hallo', '68616c6c6f'),
    (
      'base16',
      'Bei hü die Hex geht links,',
      '4265692068c3bc20646965204865782067656874206c696e6b732c',
    ),
    ('base32', '', ''),
    ('base32', 'f', 'MY======'),
    ('base32', 'fo', 'MZXQ===='),
    ('base32', 'foo', 'MZXW6==='),
    ('base32', 'foob', 'MZXW6YQ='),
    ('base32', 'fooba', 'MZXW6YTB'),
    ('base32', 'foobar', 'MZXW6YTBOI======'),
    ('base58', '', ''),
    ('base58', '0', '1'),
    ('base58', '57', 'Z'),
    ('base58', '58', '21'),
    ('base58', '3429289555', '6e31iZ'),
    ('base85', '', ''),
    ('base85', 'cache bei 12.345 09.768', r'<~@prk\AKYGnBco,c/i,=A+>>f.2`<V~>'),
    ('base85', '\x00\x00\x00\x00\x00', '<~z!!~>'),
    ('base91', '', ''),
    ('base91', 'test', 'fPNKd'),
    ('base91', 'This is an encoded string', 'nX,<:WRT%yV%!5:maref3+1RrUb64^M'),
    ('base122', '', ''),
    ('base122', 'GC Wizard', '#Pd\x05;%ta9\x19ހ'),
    (
      'base122',
      'cache bei nord 123 ost 567',
      '1X,6C\x14@b2Z\$\x06s=dd\x10\fң\x19\x01^s:\b\x06S1ߜ',
    ),
  ]) {
    test('$member "$plain"', () async {
      expect(await run(member, 'encode', plain), code);
      expect(await run(member, 'decode', code), plain);
    });
  }

  test('beliebige Bytes überstehen beide Richtungen', () {
    final random = Random(1);
    for (var i = 0; i < 2000; i++) {
      // Viele kleine Werte, damit Nullgruppen und verbotene Blöcke vorkommen.
      final max = i.isEven ? 256 : 3;
      final bytes = Uint8List.fromList([
        for (var j = random.nextInt(24); j > 0; j--) random.nextInt(max),
      ]);
      for (final (encode, decode) in [
        (encodeBase16, decodeBase16),
        (encodeBase32, decodeBase32),
        (encodeBase64, decodeBase64),
        (encodeBase85, decodeBase85),
        (encodeBase91, (String s) => Ok(decodeBase91(s))),
        (encodeBase122, decodeBase122),
      ]) {
        final code = encode(bytes);
        expect((decode(code) as Ok<Uint8List>).value, bytes, reason: code);
      }
      expect(encodeBase64(bytes), base64.encode(bytes));
    }
  });

  test(
    'Schreibweisen: Leerraum, Großschreibung, fehlende Füllzeichen',
    () async {
      expect(await run('base16', 'decode', '68 61 6C\n6c 6F'), 'hallo');
      expect(await run('base32', 'decode', 'mzxw 6'), 'foo');
      expect(await run('base85', 'decode', r'@prk\ AKYGn'), 'cache be');
      expect(await run('base91', 'decode', 'fP NKd\n'), 'test');
      expect(
        await run('base122', 'decode', '#Pd\x05;%ta9\x19ހ\n'),
        'GC Wizard',
      );
    },
  );

  test('Text ohne UTF-8 wird als Latin-1 gelesen', () async {
    expect(await run('base16', 'decode', '68fc'), 'hü');
  });

  test('Base58 mit Zahlen über 64 Bit', () async {
    const number = '123456789012345678901234567890';
    final code = await run('base58', 'encode', number);
    expect(await run('base58', 'decode', code!), number);
  });

  for (final (member, mode, input, error) in const [
    ('base16', 'decode', 'kl', 'error_base_character'),
    ('base16', 'decode', '686', 'error_base_length'),
    ('base32', 'decode', 'MZX1', 'error_base_character'),
    ('base32', 'decode', 'MZXW6Y', 'error_base_length'),
    ('base58', 'encode', 'hallo', 'error_base_number'),
    ('base58', 'encode', '-5', 'error_base_number'),
    ('base58', 'decode', '6e0', 'error_base_character'),
    ('base85', 'decode', 'Ö', 'error_base_character'),
    ('base85', 'decode', '!!z', 'error_base_character'),
    ('base85', 'decode', 'uuuuu', 'error_base_character'),
    ('base85', 'decode', '@prk\\A', 'error_base_length'),
    ('base122', 'decode', '"', 'error_base_character'),
    ('base122', 'decode', '€', 'error_base_character'),
  ]) {
    test('Fehler: $member $mode "$input"', () async {
      final result = await runErr('base', {
        'member': member,
        'mode': mode,
        'input': input,
      });
      expect(result.code, error);
      expect(result.fields['field'], 'input');
    });
  }

  test('ein Bild kommt als Datei zurück', () async {
    final image = img.Image(width: 2, height: 2);
    for (final (bytes, mime) in [
      (img.encodePng(image), 'image/png'),
      (img.encodeJpg(image), 'image/jpeg'),
      (img.encodeGif(image), 'image/gif'),
      (img.encodeBmp(image), 'image/bmp'),
      (img.encodeTiff(image), 'image/tiff'),
    ]) {
      final output = await runOk('base64', {
        'mode': 'decode',
        'input': base64.encode(bytes),
      }) as BinaryOutput;
      expect(output.mime, mime);
      expect(output.bytes, bytes);
    }
  });

  test('andere Dateien erkennt der Anfang', () async {
    Future<ToolOutput> decode(List<int> bytes) =>
        runOk('base64', {'mode': 'decode', 'input': base64.encode(bytes)});
    for (final (start, extension) in [
      ([0x50, 0x4B, 3, 4, 20, 0, 0, 0], 'zip'),
      ([...ascii.encode('%PDF-1.4\n'), 0xE2, 0xE3], 'pdf'),
      ([...ascii.encode('%PDF-1.4\nnur lesbar')], 'pdf'),
      ([...ascii.encode('RIFF'), 9, 0, 0, 0, ...ascii.encode('WAVE')], 'wav'),
      ([2, 0x0A, ...ascii.encode('CART'), 0, 1], 'gwc'),
      ([0x1F, 0x8B, 8, 0], 'gz'),
    ]) {
      final file = await decode(start) as BinaryOutput;
      expect(file.name, 'decoded.$extension');
      expect(file.bytes, start);
    }
    // Weder kurze Kennungen noch unbekannte Bytes machen aus Text eine Datei.
    for (final text in ['MZ grüßt', 'BZh – Hallo', 'Grüße', 'a\u0001b']) {
      expect((await decode(utf8.encode(text))).copy, text);
    }
    expect((await decode(latin1.encode('MZ grüßt'))).copy, 'MZ grüßt');
    expect((await decode([0, 0xFF, 7])).copy, '\u0000ÿ\u0007');
  });

  test('Text wird nicht für ein Bild gehalten', () {
    expect(imageTypeOf(utf8.encode('BMW fährt nach Norden')), isNull);
    final random = Random(2);
    for (var i = 0; i < 2000; i++) {
      imageTypeOf(
        Uint8List.fromList([
          ...const [
            [0x42, 0x4D],
            [0xFF, 0xD8],
            [0x49, 0x49, 0x2A, 0],
            <int>[],
          ][i % 4],
          for (var j = random.nextInt(30); j > 0; j--) random.nextInt(4),
        ]),
      );
    }
  });
}
