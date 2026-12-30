/// Piet-Programme ausführen und schreiben.
library;

import 'dart:io';

import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/crypto/piet/logic/piet_image.dart';
import 'package:image/image.dart' show Image;
import 'package:test/test.dart';

import 'support/run_tool.dart';

FileValue _file(String name) =>
    FileValue(name, File('test/resources/piet/$name').readAsBytesSync());

Future<String> _run(FileValue file, [String input = '']) async {
  final output = await runOk('piet', {
    'mode': 'decode',
    'file': file,
    'program_input': input,
  });
  return switch (output) {
    TextOutput(:final display) => display,
    SectionsOutput(:final sections) =>
      sections
          .map((s) => s.output)
          .map((o) {
            return switch (o) {
              TextOutput(:final display) => display,
              TableOutput(:final rows) => rows.first.first,
              _ => '?',
            };
          })
          .join('|'),
    _ => '$output',
  };
}

void main() {
  for (final (name, input, expected) in [
    ('piet_nhello.gif', '', 'hello world!\n'),
    ('piet_hello_world.png', '', 'Hello world!'),
    ('piet_hello_world_big.png', '', 'Hello world!'),
    ('Piet_hello_artistic.gif', '', 'Hello, world!\n'),
    ('piet_helloworld_mondrian_big.png', '', 'Hello, world!\n'),
    ('Piet_nprime.gif', '5', 'Y\n'),
    ('Piet_nprime.gif', '6', 'N\n'),
    ('Piet_nprime.gif', '7', 'Y\n'),
    ('piet_hi.png', '', 'Hi\n'),
    ('piet_loop.gif', '', '10\n9\n8\n7\n6\n5\n4\n3\n2\n1\n'),
    (
      'Piet_nfib.gif',
      '',
      '0\n1\n1\n2\n3\n5\n8\n13\n21\n34\n55\n89\n144\n233\n377\n610\n987\n',
    ),
    // Rollt tiefer, als der Stapel ist. Die alte App nahm die zwei Werte weg.
    ('piet_hanoi_big.gif', '', '-5\b2-6 0\b-2\b'),
    ('Piet_alpha_filled.png', '', 'abcdefghijklmnopqrstuvwxyz'),
    (
      'Piet_fizzbuzz.png',
      '',
      '1\n2\nFizz\n4\nBuzz\nFizz\n7\n8\nFizz\nBuzz\n11\nFizz\n13\n14\nFizzBuzz\n16\n',
    ),
    ('piet_factorial_big.png', '3', '6'),
    ('piet_factorial_big.png', '5', '120'),
    ('piet_factorial_big.png', '7', '5040'),
    ('Piet_power2_big.png', '5 2', '25'),
    ('Piet_power2_big.png', '2 100', '1267650600228229401496703205376'),
    ('Piet_tetris.png', '', 'Tetris'),
    ('piet_coords.png', '', 'N 51 01.129 E 013 48.625'),
  ]) {
    test('$name „$input“', () async {
      expect(await _run(_file(name), input), expected);
    });
  }

  /// Ein Programm aus einer Zeile von Blöcken: je Schritt Farbe und Länge.
  FileValue line(List<(int, int)> blocks, {int scale = 1}) {
    final cells = [
      for (final (color, length) in blocks) ...List.filled(length, color),
    ];
    return cellsPng('a.png', cells.length, 1, cells, pietColors, scale: scale);
  }

  /// Zeile aus Befehlen; hinter jedem steht die Größe des nächsten Blocks.
  FileValue commands(int first, List<(int, int)> steps, {int scale = 1}) {
    var hue = 0, light = 0;
    final blocks = [(0, first)];
    for (final (command, size) in steps) {
      hue = (hue + command ~/ 3) % 6;
      light = (light + command % 3) % 3;
      blocks.add((hue * 3 + light, size));
    }
    return line(blocks, scale: scale);
  }

  /// Führt nur den Hinweg aus: Danach steht Eingabe an, die fehlt.
  Future<String> once(int first, List<(int, int)> steps) async {
    final text = await _run(commands(first, [...steps, (14, 1)]));
    return text.split('|').first;
  }

  test('rechnet nach der Beschreibung', () async {
    // 7 / 0 und 7 mod 0 zählen nicht: 0 und 7 bleiben auf dem Stapel.
    expect(
      await once(7, [(1, 1), (1, 1), (8, 1), (6, 1), (16, 1), (16, 1)]),
      '07',
    );
    expect(
      await once(7, [(1, 1), (1, 1), (8, 1), (7, 1), (16, 1), (16, 1)]),
      '07',
    );
    // 0 / 3 = 0
    expect(await once(1, [(1, 1), (8, 3), (1, 1), (6, 1), (16, 1)]), '0');
    // (1 - 5) mod 3 = 2
    expect(
      await once(1, [(1, 5), (1, 1), (4, 3), (1, 1), (7, 1), (16, 1)]),
      '2',
    );
    // Fehlen Werte, zählt der Befehl nicht.
    expect(await once(4, [(1, 1), (3, 1), (13, 1), (16, 1)]), '4');
  });

  test('rollt den Stapel', () async {
    // 1 2 3, Tiefe 3, einmal: 3 1 2
    const roll = [(1, 2), (1, 3), (1, 3), (1, 1), (1, 1)];
    expect(await once(1, [...roll, (13, 1), (16, 1), (16, 1), (16, 1)]), '213');
    // Tiefe 9 gibt es nicht: Alles bleibt liegen.
    expect(
      await once(1, [(1, 9), (1, 1), (1, 1), (13, 1), (16, 1), (16, 1)]),
      '19',
    );
  });

  test('liest Zahlen und Zeichen', () async {
    final sum = commands(1, [(14, 1), (14, 1), (3, 1), (16, 1), (2, 1)]);
    expect((await _run(sum, '5 -7')).split('|').first, startsWith('-2'));
    expect(
      (await runErr('piet', {'mode': 'decode', 'file': sum})).code,
      'error_program_no_input',
    );
  });

  test('findet aus Weiß heraus und hört dort auf', () async {
    const w = pietWhite, b = pietBlack;
    // Ein Gang mit sechs Ecken; am Ende der letzten Farbwechsel.
    const cells = [
      0, 1, w, w, w, w, w, //
      b, b, b, b, b, b, w,
      b, w, w, w, w, b, w,
      b, w, b, b, w, b, w,
      b, w, b, 0, w, b, w,
      b, w, b, b, b, b, w,
      b, w, w, w, w, w, w,
    ];
    final file = cellsPng('a.png', 7, 7, cells, pietColors, scale: 3);
    final output = await runOk('piet', {
      'mode': 'decode',
      'file': file,
      'steps': true,
    });
    final sections = (output as SectionsOutput).sections;
    final rows = sections
        .map((s) => s.output)
        .whereType<TableOutput>()
        .last
        .rows;
    expect(rows.map((r) => r.first), containsAll(['1,0', '3,4']));
  });

  test('Größe eines Codels', () async {
    // Kein Block ist nur einen Codel breit; die Größe ist trotzdem 3.
    PietImage size(FileValue file, [int codel = 0]) => readPiet(
      imageSamples((readImage(file) as Ok<Image>).value, channels: 3),
      codel,
    )!;
    final file = line([(0, 6), (1, 9), (2, 6)]);
    final tall = cellsPng(
      'a.png',
      21,
      9,
      [
        for (var y = 0; y < 9; y++) ...[
          ...List.filled(6, 0), ...List.filled(9, 1), ...List.filled(6, 2), //
        ],
      ],
      pietColors,
      scale: 1,
    );
    expect(size(tall).codel, 3);
    expect(size(file, 3).width, 7);
  });

  test('schreibt Programme, die es wieder liest', () async {
    for (final text in [
      'A',
      '\n\tzz',
      'Größe 5 €',
      '\u0001\u0001\u0002',
      'N 51° 01.129 E 013° 48.625',
      '😀a',
      'ab' * 150,
    ]) {
      final output = await runOk('piet', {'mode': 'encode', 'text': text});
      final image = output as BinaryOutput;
      expect(await _run(FileValue('p.png', image.bytes)), text);
    }
    expect(
      (await runErr('piet', {'mode': 'encode', 'text': '\u0000'})).code,
      'error_program_character',
    );
  });

  test('Bilder ohne Programm', () async {
    // Nur Weiß, nur Schwarz: Es passiert nichts.
    expect(await _run(line([(pietWhite, 5)])), '');
    expect(await _run(line([(pietBlack, 5)])), '');
    expect(
      (await runErr('piet', {
        'mode': 'decode',
        'file': FileValue('a.png', File('pubspec.yaml').readAsBytesSync()),
      })).code,
      'error_file_type',
    );
  });
}
