// Versteckte Daten, LSB-Steganografie, Magisches Auge, Farbkorrektur.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:gcw_core/domain/files/file_length.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import 'support/run_tool.dart';

FileValue resource(String name) =>
    FileValue(name, File('test/resources/$name').readAsBytesSync());

BinaryOutput firstFile(ToolOutput output) =>
    (output as SectionsOutput).sections.first.output as BinaryOutput;

FileValue image(int width, int height, int Function(int x, int y) color) {
  final image = img.Image(width: width, height: height);
  for (final p in image) {
    final value = color(p.x, p.y);
    p.setRgb(value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF);
  }
  return FileValue('a.png', img.encodePng(image));
}

Uint8List zip(Map<String, List<int>> files) {
  final archive = Archive();
  files.forEach((name, bytes) => archive.add(ArchiveFile.bytes(name, bytes)));
  return ZipEncoder().encodeBytes(archive);
}

Uint8List join(List<List<int>> parts) =>
    Uint8List.fromList([for (final part in parts) ...part]);

List<int> hex(String text) => [
  for (final byte in text.split(' ')) int.parse(byte, radix: 16),
];

void main() {
  final picture = image(40, 30, (x, y) => (x * 6 << 16) + (y * 8 << 8) + x * y);

  group('Länge einer Datei', () {
    final image = img.decodePng(picture.bytes)!;
    final content = List.filled(700, 0x41);
    final files = <String, List<int>>{
      'PNG': picture.bytes,
      'JPG': img.encodeJpg(image),
      'GIF': img.encodeGif(image),
      'BMP': img.encodeBmp(image),
      'ZIP': zip({'a.txt': content, 'b/c.txt': content}),
      'TAR': TarEncoder().encodeBytes(
        Archive()..add(ArchiveFile.bytes('a.txt', content)),
      ),
      'WAV': join([
        ascii.encode('RIFF'),
        hex('28 00 00 00'),
        ascii.encode('WAVE'),
        List.filled(36, 1),
      ]),
      // Kopf, 4 Byte Daten, 2 Byte Verzeichnis
      '7Z': hex(
        '37 7A BC AF 27 1C 00 04 00 00 00 00 04 00 00 00 00 00 00 00 '
        '02 00 00 00 00 00 00 00 00 00 00 00 01 02 03 04 05 06',
      ),
      // Hauptkopf, Datei mit 3 Byte Daten, Ende
      'RAR 4': hex(
        '52 61 72 21 1A 07 00 CF 90 73 00 00 0D 00 00 00 00 00 00 00 '
        '00 00 74 00 80 0B 00 03 00 00 00 AA BB CC C4 3D 7B 00 40 07 00',
      ),
      'RAR 5': hex(
        '52 61 72 21 1A 07 01 00 00 00 00 00 03 01 00 00 '
        '00 00 00 00 03 02 02 03 AA BB CC 00 00 00 00 03 05 00 00',
      ),
      // Vier Blöcke MPEG 1 Layer III mit 32 kbit/s und 44,1 kHz, dann ID3v1
      'MP3': join([
        for (var i = 0; i < 4; i++) ...[
          hex('FF FB 10 00'),
          List.filled(100, 0x55),
        ],
        ascii.encode('TAG'),
        List.filled(125, 0x20),
      ]),
    };
    files.forEach((name, content) {
      final bytes = Uint8List.fromList(content);
      test(name, () {
        expect(fileLength(bytes), bytes.length);
        expect(fileLength(join([bytes, ascii.encode('XYZ')])), bytes.length);
        for (var end = 0; end < bytes.length; end += 1 + bytes.length ~/ 97) {
          final part = Uint8List.sublistView(bytes, 0, end);
          expect(fileLength(part) ?? 0, lessThanOrEqualTo(end));
        }
      });
    });
  });

  group('Versteckte Daten', () {
    Future<List<String>> find(Uint8List bytes, [String name = 'a.jpg']) async {
      final output = await runOk('hiddendata', {
        'mode': 'decode',
        'file': FileValue(name, bytes),
      });
      final table = (output as SectionsOutput).sections.first.output;
      return [for (final row in (table as TableOutput).rows) row.join(' ')];
    }

    test('findet Angehängtes, Archive und Vorschaubilder', () async {
      // Dieselben Funde wie im Test der alten App
      expect(await find(resource('hidden_4.jpg').bytes), [
        'hidden_1.zip ZIP 11729',
        'hidden_1.zip/lat.mp3 MP3 31857',
        'hidden_1.zip/lat.mp3/hidden_2.jpg JPG 14942',
        'hidden_1.zip/lat.mp3/hidden_2.jpg/hidden_3.jpg JPG 2551',
        'hidden_1.zip/lat.mp3/hidden_2.jpg/hidden_4.jpg JPG 2551',
        'hidden_1.zip/lat.mp3/hidden_5.zip ZIP 175',
        'hidden_1.zip/lat.mp3/hidden_5.zip/lon.txt TXT 63',
        'hidden_6.jpg JPG 1670',
        'hidden_7.jpg JPG 1670',
      ]);
    });

    test('findet eine Datei mitten in unbekannten Daten', () async {
      expect(
        await find(
          join([
            List.filled(50, 0xEE),
            picture.bytes,
            [1, 2, 3],
          ]),
        ),
        ['hidden_1.png PNG ${picture.size}'],
      );
    });

    test('packt gz und bz2 aus', () async {
      final content = utf8.encode('geheim');
      expect(await find(GZipEncoder().encodeBytes(content), 'a.txt.gz'), [
        'a.txt TXT 6',
      ]);
      expect(await find(BZip2Encoder().encodeBytes(content), 'a.txt.bz2'), [
        'a.txt TXT 6',
      ]);
    });

    test('versteckt Datei und Text und findet beides wieder', () async {
      final secret = zip({'a.txt': utf8.encode('N 52° 1.234')});
      final hidden = firstFile(
        await runOk('hiddendata', {
          'mode': 'encode',
          'file': picture,
          'secret': FileValue('b.zip', secret),
          'text': 'Größe 1 €',
        }),
      );
      expect(hidden.name, 'a.png');
      expect(hidden.mime, 'image/png');
      expect(hidden.bytes.length, picture.size + secret.length + 13);
      expect(await find(hidden.bytes), [
        'hidden_1.zip ZIP ${secret.length}',
        'hidden_1.zip/a.txt TXT 12',
        'hidden_2.txt TXT 13',
      ]);
      final output = await runOk('hiddendata', {
        'mode': 'decode',
        'file': hidden.toFile(),
      });
      expect(
        [
          for (final section in (output as SectionsOutput).sections)
            if (section.output case TextOutput(:final display)) display,
        ],
        ['N 52° 1.234', 'Größe 1 €'],
      );
    });

    test('liest ein ZIP, dem die alte App das Ende abschnitt', () async {
      final secret = zip({'a.txt': utf8.encode('geheim')});
      var end = secret.length;
      while (secret[end - 1] == 0) {
        end--;
      }
      expect(end, lessThan(secret.length));
      expect(await find(join([picture.bytes, secret.sublist(0, end)])), [
        'hidden_1.zip ZIP $end',
        'hidden_1.zip/a.txt TXT 6',
      ]);
    });

    test('nennt Dateien mit Passwort, ohne sie zu öffnen', () async {
      final archive = Archive()
        ..add(ArchiveFile.bytes('a.txt', utf8.encode('geheim')));
      final locked = ZipEncoder(password: 'x').encodeBytes(archive);
      expect(await find(locked, 'a.zip'), ['a.txt hiddendata.unreadable 6']);
    });

    test('meldet, wenn nichts zu finden oder zu verstecken ist', () async {
      expect(
        (await runErr('hiddendata', {'mode': 'decode', 'file': picture})).code,
        'error_hiddendata_none',
      );
      expect(
        (await runErr('hiddendata', {'mode': 'encode', 'file': picture})).code,
        'error_hiddendata_nothing_to_hide',
      );
    });
  });

  group('LSB-Steganografie', () {
    Future<String> read(FileValue file, [String key = '']) async =>
        (await runOk('stegano', {
          'mode': 'decode',
          'file': file,
          'key': key,
        }) as TextOutput).display;
    Future<FileValue> write(FileValue file, String text, [String key = '']) =>
        runOk('stegano', {
          'mode': 'encode',
          'file': file,
          'message': text,
          'key': key,
        }).then((output) => firstFile(output).toFile());

    test('liest ein Bild der alten App mit Schlüssel', () async {
      final file = resource('stegano_key_test.png');
      expect(await read(file, 'test'), 'test message');
      for (final key in ['test1', 'falsch', 'schlüssel']) {
        final error = await runErr('stegano', {
          'mode': 'decode',
          'file': file,
          'key': key,
        });
        expect(error.code, 'error_stegano_key');
      }
    });

    test('hin und zurück in jeder Bildart, fast ohne Änderung', () async {
      final color = img.decodePng(picture.bytes)!;
      final kinds = {
        'Deckkraft': color.convert(numChannels: 4, alpha: 128),
        'Graustufen': img.grayscale(color.clone()).convert(numChannels: 1),
        'Farbtabelle': img.quantize(color.clone(), numberOfColors: 16),
        '16 Bit': color.convert(format: img.Format.uint16),
      };
      for (final MapEntry(key: name, value: image) in kinds.entries) {
        final file = FileValue('a.png', img.encodePng(image));
        for (final (text, key) in [
          ('hallo', ''),
          ('Grüße, 1 €', ''),
          ('Grüße, 1 €', 'schlüssel'),
        ]) {
          final hidden = await write(file, text, key);
          expect(await read(hidden, key), text, reason: '$name $key');
          final before = img
              .decodePng(file.bytes)!
              .convert(format: img.Format.uint8, numChannels: 4);
          final after = img.decodePng(hidden.bytes)!.convert(numChannels: 4);
          final a = before.getBytes(), b = after.getBytes();
          for (var i = 0; i < a.length; i++) {
            expect((a[i] - b[i]).abs(), lessThan(2), reason: name);
          }
        }
      }
    });

    test('nennt Fehler beim Namen', () async {
      final tiny = image(5, 5, (_, _) => 0);
      Future<String> error(Map<String, Object?> values) async =>
          (await runErr('stegano', values)).code;
      expect(
        await error({'mode': 'decode', 'file': tiny}),
        'error_stegano_none',
      );
      expect(
        await error({'mode': 'encode', 'file': tiny, 'message': 'zu lange!!'}),
        'error_stegano_capacity',
      );
      expect(
        await error({'mode': 'decode', 'file': tiny, 'key': 'x' * 33}),
        'error_stegano_key_length',
      );
      expect(
        await error({'mode': 'encode', 'file': tiny, 'message': 'x' * 5001}),
        'error_stegano_message_length',
      );
    });
  });

  group('Magisches Auge', () {
    final hidden = image(
      480,
      120,
      (x, y) => x > 200 && x < 280 && y > 40 && y < 80 ? 0 : 0xFFFFFF,
    );

    test('erzeugt ein Bild und findet das versteckte wieder', () async {
      for (final texture in ['color', 'gray', 'image']) {
        final made = firstFile(
          await runOk('magic_eye', {
            'mode': 'encode',
            'file': hidden,
            'texture': texture,
            'pattern': image(64, 64, (x, y) => (x * 7919 + y * 104729) * 31),
            'seed': 1,
          }),
        ).toFile();
        final output = await runOk('magic_eye', {
          'mode': 'decode',
          'file': made,
        }) as SectionsOutput;
        // Der Hintergrund wiederholt sich alle 128 Punkte.
        expect((output.sections[1].output as NumberOutput).value, 128);
        final result = img.decodePng(firstFile(output).bytes)!;
        num light(int left, int top) {
          num sum = 0;
          for (var y = top; y < top + 20; y++) {
            for (var x = left; x < left + 30; x++) {
              sum += result.getPixel(x, y).luminance;
            }
          }
          return sum / 600;
        }

        // Gleiches ist schwarz, die versteckte Fläche fällt auf.
        expect(light(290, 5), lessThan(5), reason: texture);
        expect(light(290, 50), greaterThan(30), reason: texture);
      }
    });

    test('nimmt einen eigenen Versatz und nennt Fehler', () async {
      final output = await runOk('magic_eye', {
        'mode': 'decode',
        'file': picture,
        'offset': 7,
      }) as SectionsOutput;
      expect((output.sections[1].output as NumberOutput).value, 7);
      Future<String> error(Map<String, Object?> values) async =>
          (await runErr('magic_eye', values)).code;
      expect(
        await error({'mode': 'decode', 'file': picture, 'offset': 40}),
        'error_magic_eye_offset',
      );
      final narrow = image(20, 20, (x, y) => x * y);
      expect(
        await error({'mode': 'decode', 'file': narrow}),
        'error_magic_eye_width',
      );
      expect(
        await error({'mode': 'encode', 'file': picture, 'seed': 1}),
        'error_magic_eye_width',
      );
      expect(
        await error({
          'mode': 'encode',
          'file': hidden,
          'texture': 'image',
          'seed': 1,
        }),
        'error_magic_eye_pattern',
      );
    });
  });

  group('Farbkorrektur', () {
    Future<List<int>> pixel(int color, Map<String, Object?> values) async {
      final output = await runOk('image_colorcorrections', {
        'file': image(3, 3, (_, _) => color),
        ...values,
      });
      final p = img.decodePng(firstFile(output).bytes)!.getPixel(1, 1);
      return [p.r.toInt(), p.g.toInt(), p.b.toInt()];
    }

    test('ohne Änderung bleibt alles gleich', () async {
      expect(await pixel(0x123456, {}), [0x12, 0x34, 0x56]);
    });

    test('jede Einstellung wirkt', () async {
      const color = 0x6432C8; // 100, 50, 200
      for (final (values, expected) in [
        ({'invert': true}, [155, 205, 55]),
        ({'grayscale': true}, [82, 82, 82]),
        ({'brightness': 60}, [160, 110, 255]),
        ({'exposure': 50}, [50, 25, 100]),
        ({'exposure': 150}, [250, 125, 255]),
        ({'contrast': -255}, [128, 128, 128]),
        ({'gamma': 200}, [160, 113, 226]),
        ({'hue': 180}, [150, 200, 50]),
        ({'saturation': -100}, [125, 125, 125]),
        ({'red': 10, 'green': -10, 'blue': 60}, [110, 40, 255]),
        ({'edges': 100}, [0, 0, 0]),
      ]) {
        expect(await pixel(color, values), expected, reason: '$values');
      }
    });

    test('Vorschau höchstens 1000 Punkte lang, sonst volle Größe', () async {
      final file = image(1200, 30, (x, y) => x);
      for (final (size, width) in [('preview', 1000), ('original', 1200)]) {
        final output = await runOk('image_colorcorrections', {
          'file': file,
          'size': size,
        });
        expect(img.decodePng(firstFile(output).bytes)!.width, width);
      }
    });
  });
}
