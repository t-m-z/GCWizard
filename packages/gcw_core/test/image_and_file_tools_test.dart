// Binärbild, Tuppers Formel, Hex zu Datei, Hex-Ansicht, Strecken und Stauchen,
// visuelle Kryptografie.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:gcw_core/domain/files/file_type.dart';
import 'package:gcw_core/domain/randomizer/seeded_random.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/images/visual_cryptography/logic/layers.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import 'support/run_tool.dart';

ToolOutput section(ToolOutput output, String key) => (output as SectionsOutput)
    .sections
    .firstWhere((section) => section.labelKey == key)
    .output;

img.Image picture(ToolOutput output) =>
    img.decodePng((output as BinaryOutput).bytes)!;

/// Dunkle Kästchen als `#`; je Kästchen wird der Punkt in der Mitte gelesen.
String cells(ToolOutput output, int scale, {int border = 0}) {
  final image = picture(output);
  return [
    for (var y = border + scale ~/ 2; y < image.height - border; y += scale)
      [
        for (var x = border + scale ~/ 2; x < image.width - border; x += scale)
          image.getPixel(x, y).luminance < 128 ? '#' : '.',
      ].join(),
  ].join('\n');
}

FileValue drawing(String text, [int scale = 1]) {
  final lines = text.split('\n');
  final image = img.Image(
    width: lines.first.length * scale,
    height: lines.length * scale,
  );
  for (final pixel in image) {
    final value = lines[pixel.y ~/ scale][pixel.x ~/ scale] == '#' ? 0 : 255;
    pixel.setRgb(value, value, value);
  }
  return FileValue('a.png', img.encodePng(image));
}

void main() {
  group('Hex zu Datei', () {
    Future<List<int>> bytes(String input, [String digits = 'auto']) async =>
        (section(
          await runOk('hexstring2file', {'input': input, 'digits': digits}),
          'hexstring2file.file',
        ) as BinaryOutput).bytes;

    test('liest übliche Schreibweisen, auch das letzte Byte', () async {
      for (final input in [
        '504B03FF',
        '50 4b 3 ff',
        '0x50, 0x4B, 0x03, 0xFF',
        r'\x50\x4B\x03\xFF',
        '50h 4Bh 03h FFh',
        '01010000 01001011 00000011 11111111',
      ]) {
        expect(await bytes(input), [0x50, 0x4B, 3, 0xFF], reason: input);
      }
      expect(await bytes('0100', 'hex'), [1, 0]);
    });

    test('meldet falsche Eingaben', () async {
      Future<String> error(String input) async => (await runErr(
        'hexstring2file',
        {'input': input, 'digits': 'auto'},
      )).code;
      expect(await error('50 4X'), 'error_hexstring2file_sign');
      expect(await error('504B0'), 'error_hexstring2file_odd');
      expect(await error('0101'), 'error_hexstring2file_bits');
      expect(await error('--'), 'error_hexstring2file_empty');
    });

    test('zeigt Text und den Inhalt von Archiven', () async {
      final text = await runOk('hexstring2file', {
        'input': '48 C3 A4 0A',
        'digits': 'auto',
      });
      expect(section(text, 'hexstring2file.text').copy, 'Hä\n');

      final zip = ZipEncoder().encode(
        Archive()..addFile(ArchiveFile.string('a/b.txt', 'hallo')),
      );
      final output = await runOk('hexstring2file', {
        'input': [for (final b in zip) b.toRadixString(16).padLeft(2, '0')]
            .join(),
        'digits': 'auto',
      });
      expect((section(output, 'hexstring2file.content') as TableOutput).rows, [
        ['a/b.txt', '5'],
      ]);
    });

    test('erkennt Dateitypen', () {
      String type(List<int> bytes) =>
          fileTypeOf(Uint8List.fromList(bytes)).extension;
      expect(type([0x1F, 0x8B, 8, 0]), 'gz');
      expect(type([...latin1.encode('RIFF'), 1, 2, 3, 4]), 'bin');
      expect(
        type([
          ...latin1.encode('RIFF'),
          1,
          2,
          3,
          0xFF,
          ...latin1.encode('WAVE'),
        ]),
        'wav',
      );
      expect(type(latin1.encode('MZ ist ein Kürzel')), 'exe');
      expect(type(utf8.encode('MZ ist ein Kürzel')), 'txt');
      expect(type([1, 2, 3]), 'bin');
      expect(
        type([...List.filled(257, 0), ...latin1.encode('ustar'), 0]),
        'tar',
      );
    });
  });

  test('Hex-Ansicht: Ausschnitt und Ansichten', () async {
    Future<String?> dump(Map<String, Object?> values) async =>
        (await runOk('hex_dump', {
          'file': FileValue(
            'a.bin',
            Uint8List.fromList([for (var i = 0; i < 256; i++) i]),
          ),
          'view': 'dump',
          'start': 0,
          'lines': 64,
          'width': 16,
          ...values,
        })).copy;
    expect(
      await dump({'start': 0x41, 'lines': 2, 'width': 4}),
      'a.bin · 256 B\n'
      '00000041  41 42 43 44  |ABCD|\n'
      '00000045  45 46 47 48  |EFGH|\n'
      '… +183 B',
    );
    expect(
      await dump({'view': 'hex', 'start': 250, 'width': 4}),
      'FA FB FC FD\nFE FF',
    );
    expect(
      await dump({'view': 'text', 'start': 0xE4, 'lines': 1, 'width': 3}),
      'äåæ',
    );
    expect(
      (await runErr('hex_dump', {
        'file': FileValue('a', Uint8List(3)),
        'view': 'dump',
        'start': 3,
        'lines': 1,
        'width': 1,
      })).code,
      'error_field_range',
    );
  });

  group('Binärbild', () {
    Future<ToolOutput> run(
      String input, [
      String layout = 'lines',
      int count = 1,
      bool invert = false,
    ]) => runOk('binary2image', {
      'input': input,
      'layout': layout,
      'count': count,
      'invert': invert,
    });
    Future<String> image(
      String input, [
      String layout = 'lines',
      int count = 1,
      bool invert = false,
    ]) async => cells(
      section(await run(input, layout, count, invert), 'binary2image.image'),
      20,
      border: 10,
    );

    test('Zeilen aus dem Text, Quadrat, Zeilen und Spalten', () async {
      expect(await image('01\n10\n'), '.#\n#.');
      expect(await image('0110', 'square'), '.#\n#.');
      expect(await image('011100', 'rows', 2), '.##\n#..');
      expect(await image('011100', 'columns', 2), '.#\n##\n..');
      expect(await image('01110', 'rows', 2), '.##\n#..');
      expect(await image('01\n10', 'lines', 1, true), '#.\n.#');
    });

    test('ein Text ohne Zeilenumbruch wird ein Strichcode', () async {
      final output = await run('0110');
      expect(section(output, 'binary2image.size').copy, '4 × 51');
    });

    test('andere Zeichen: Trenner und seltene zählen nicht', () async {
      expect(await image('AB BA', 'square'), '.#\n#.');
      expect(await image('xxxyyz', 'square'), '...\n##.');
      expect(
        (await runErr('binary2image', {
          'input': '000',
          'layout': 'lines',
          'count': 1,
          'invert': false,
        })).code,
        'error_binary2image_signs',
      );
    });
  });

  group('Tuppers Formel', () {
    Future<ToolOutput> decode(String k, [int w = 106, int h = 17, int c = 2]) =>
        runOk('tupper_formula', {
          'mode': 'decode',
          'k': k,
          'width': w,
          'height': h,
          'colors': c,
        });
    Future<String?> encode(String board, int w, int h, [int c = 2]) async =>
        section(
          await runOk('tupper_formula', {
            'mode': 'encode',
            'board': board,
            'width': w,
            'height': h,
            'colors': c,
          }),
          'tupper_formula.k',
        ).copy;

    test('rechnet wie die Formel und findet k wieder', () async {
      final h = BigInt.from(17);
      final k = BigInt.parse('9' * 540) ~/ h * h;
      final output = await decode('$k');
      final text = cells(
        section(output, 'tupper_formula.image'),
        5,
        border: 10,
      );
      // ⌊⌊y/17⌋ · 2^(−17x − (y mod 17))⌋ mod 2, oben ist y = k + 16.
      bool formula(int x, int row) {
        final y = k + BigInt.from(16 - row);
        return (y ~/ h >> 17 * x + (y % h).toInt()).isOdd;
      }

      expect(
        text,
        [
          for (var row = 0; row < 17; row++)
            [for (var x = 0; x < 106; x++) formula(x, row) ? '#' : '.'].join(),
        ].join('\n'),
      );
      expect(section(output, 'tupper_formula.needed').copy, '106');
      expect(await encode(text, 106, 17), '$k');
    });

    test('mehrere Farben und jede Höhe', () async {
      // Unten links zählt am wenigsten: k = (1·3⁰ + 2·3³) · 2
      expect(await encode('.2\n1.', 2, 2, 3), '110');
      final image = picture(
        section(await decode('110', 2, 2, 3), 'tupper_formula.image'),
      );
      expect(image.getPixel(20, 40).r, 0);
      expect(image.getPixel(40, 20).g, 0xAA);
      expect(image.getPixel(20, 20).r, 255);
      // Auch wenn auf dem Brett nur eine Farbe vorkommt.
      expect(await encode('5', 1, 1, 8), '5');
    });

    test(
      'k zwischen zwei Vielfachen verschiebt das Bild wie die Formel',
      () async {
        final full = await decode(
          await encode('#.\n##\n.#', 2, 3) as String,
          2,
          3,
        );
        expect(
          cells(section(full, 'tupper_formula.image'), 20, border: 10),
          '#.\n##\n.#',
        );
        final k = BigInt.parse(await encode('#.\n##\n.#', 2, 3) as String);
        final moved = await decode('${k + BigInt.one}', 2, 3);
        expect(
          cells(
            section(moved, 'tupper_formula.image'),
            20,
            border: 10,
          ).split('\n').skip(1),
          ['#.', '##'],
        );
      },
    );

    test('Bild als Eingabe, Fehler', () async {
      final output = await runOk('tupper_formula', {
        'mode': 'encode',
        'board': '',
        'file': drawing('#.\n.#'),
        'width': 4,
        'height': 2,
        'colors': 2,
      });
      final k = section(output, 'tupper_formula.k').copy!;
      expect(k, await encode('.#..\n..#.', 4, 2));
      expect(
        (await runErr('tupper_formula', {
          'mode': 'decode',
          'k': 'abc',
          'width': 4,
          'height': 2,
          'colors': 2,
        })).code,
        'error_tupper_formula_k',
      );
    });
  });

  test('Strecken und Stauchen', () async {
    Future<ToolOutput> stretch(int width, int height) => runOk(
      'image_stretchshrink',
      {'file': drawing('#.\n.#'), 'width': width, 'height': height},
    );
    final wide = await stretch(200, 100);
    expect(cells(section(wide, 'image_stretchshrink.result'), 1), '##..\n..##');
    expect(section(wide, 'image_stretchshrink.size').copy, '4 × 2');
    final small = await stretch(1, 50);
    expect(section(small, 'image_stretchshrink.size').copy, '1 × 1');
  });

  group('Visuelle Kryptografie', () {
    const secret =
        '#....#..##\n.#..#..#..\n..##...##.\n..##......\n.#..#.####\n#....#...#';
    Future<ToolOutput> decode(
      ToolOutput first,
      FileValue second,
      int dx,
      int dy,
    ) => runOk('visual_cryptography', {
      'mode': 'decode',
      'first': (first as BinaryOutput).toFile(),
      'second': second,
      'offset_x': dx,
      'offset_y': dy,
    });

    test('verschlüsseln und wieder entschlüsseln', () async {
      for (final (dx, dy, size) in [(0, 0, 1), (3, -2, 3), (-1, 4, 2)]) {
        final output = await runOk('visual_cryptography', {
          'mode': 'encode',
          'file': drawing(secret),
          'offset_x': dx,
          'offset_y': dy,
          'scale': 100,
          'pixel_size': size,
          'seed': 7,
        });
        final result = await decode(
          section(output, 'visual_cryptography.first'),
          (section(output, 'visual_cryptography.second') as BinaryOutput)
              .toFile(),
          dx,
          dy,
        );
        expect(
          cells(section(result, 'visual_cryptography.cleaned'), 20),
          secret,
          reason: '$dx $dy $size',
        );
      }
    });

    test('eine Folie allein verrät nichts: je Punkt zwei von vier', () {
      final image = Layer(20, 20, Uint8List(400)..fillRange(0, 200, 1));
      final (first, second) = split(image, 0, 0, SeededRandom(1));
      for (final layer in [first, second]) {
        for (var y = 0; y < 40; y += 2) {
          for (var x = 0; x < 40; x += 2) {
            expect(
              layer.at(x, y) +
                  layer.at(x + 1, y) +
                  layer.at(x, y + 1) +
                  layer.at(x + 1, y + 1),
              2,
            );
          }
        }
      }
    });

    test('mit Schlüsselbild, auch vergrößert', () async {
      final (key, _) = split(Layer(10, 6), 0, 0, SeededRandom(3));
      for (final scale in [1, 3]) {
        final keyFile = drawing(
          [
            for (var y = 0; y < key.height; y++)
              [
                for (var x = 0; x < key.width; x++)
                  key.at(x, y) == 1 ? '#' : '.',
              ].join(),
          ].join('\n'),
          scale,
        );
        final output = await runOk('visual_cryptography', {
          'mode': 'encode',
          'file': drawing(secret),
          'key': keyFile,
          'offset_x': 0,
          'offset_y': 0,
          'scale': 100,
          'pixel_size': 1,
          'seed': 7,
        });
        final first = section(output, 'visual_cryptography.first');
        expect(picture(first).width, 20 * scale);
        final result = await decode(first, keyFile, 0, 0);
        expect(
          cells(section(result, 'visual_cryptography.cleaned'), 20),
          secret,
        );
      }
    });

    test('zu große Ergebnisse', () async {
      expect(
        (await runErr('visual_cryptography', {
          'mode': 'encode',
          'file': drawing(secret),
          'offset_x': 0,
          'offset_y': 0,
          'scale': 1000,
          'pixel_size': 100,
          'seed': 7,
        })).code,
        'error_image_size',
      );
    });
  });
}
