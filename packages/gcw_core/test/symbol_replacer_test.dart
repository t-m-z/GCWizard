import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _dark = [0, 0, 0, 255], _light = [255, 255, 255, 255];

/// Ein Bild aus Zeichen: `#` ist dunkel, jedes Kästchen [scale] Punkte groß.
FileValue picture(List<String> rows, {int scale = 4, List<int>? light}) {
  final width = rows.first.length * scale, height = rows.length * scale;
  return samplesPng('a.png', (
    width: width,
    height: height,
    channels: 4,
    data: Uint8List.fromList([
      for (var y = 0; y < height; y++)
        for (var x = 0; x < width; x++)
          ...rows[y ~/ scale][x ~/ scale] == '#' ? _dark : light ?? _light,
    ]),
  ));
}

/// Stellt Bilder einer Symboltabelle nebeneinander, `null` ist eine Lücke.
Future<FileValue> written(String key, List<List<String?>> lines) async {
  final body =
      toolDefinitions.firstWhere((d) => d.id == 'symboltables_$key').body
          as SymbolTableBody;
  final images = readSymbolImages(await libAssets.loadBytes(body.tablePath));
  final first = readImage(
    FileValue('a.png', images['${lines.first.first}.png']!),
  );
  final cell = (first as Ok<Picture>).value.width + 10;
  final columns = lines.map((l) => l.length).reduce((a, b) => a > b ? a : b);
  final width = columns * cell, height = lines.length * cell;
  final data = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, 255);
  for (final (row, line) in lines.indexed) {
    for (final (column, name) in line.indexed) {
      if (name == null) continue;
      final file = FileValue('$name.png', images['$name.png']!);
      final samples = imageSamples(
        (readImage(file) as Ok<Picture>).value,
        channels: 4,
      );
      for (var y = 0; y < samples.height; y++) {
        final to = ((row * cell + 5 + y) * width + column * cell + 5) * 4;
        data.setRange(
          to,
          to + samples.width * 4,
          samples.data,
          y * samples.width * 4,
        );
      }
    }
  }
  return samplesPng('$key.png', (
    width: width,
    height: height,
    channels: 4,
    data: data,
  ));
}

void main() {
  Future<({CustomOutput text, Map<String, ToolOutput> all})> run(
    FileValue file, [
    Map<String, Object?> values = const {'source': 'hand'},
  ]) async {
    final output = await runOk('symbol_replacer', {
      'file': file,
      ...values,
    }, assets: libAssets) as SectionsOutput;
    final all = {
      for (final (:labelKey, :output) in output.sections)
        labelKey.split('.').last: output,
    };
    return (text: all['text']! as CustomOutput, all: all);
  }

  List<int> groups(CustomOutput output) => [
    for (final symbol in output.data['symbols']! as List<Object?>)
      (symbol! as Map<String, Object?>)['group']! as int,
  ];
  List<List<int>> boxes(CustomOutput output) => [
    for (final symbol in output.data['symbols']! as List<Object?>)
      (symbol! as Map<String, Object?>)['box']! as List<int>,
  ];
  String edits(
    int count, {
    List<List<int>> moves = const [],
    Map<String, String> texts = const {},
  }) => jsonEncode({'count': count, 'moves': moves, 'texts': texts});

  const cross = ['.#...###..#..', '###..#.#.###.', '.#...###..#..'];

  test('zerlegt und gruppiert, Rahmen ohne Rand', () async {
    final (:text, :all) = await run(picture(cross));
    expect(boxes(text), [
      [0, 0, 12, 12],
      [20, 0, 12, 12],
      [36, 0, 12, 12],
    ]);
    expect(groups(text), [0, 1, 0]);
    expect(text.copy, '???');
    expect((all['picture']! as BinaryOutput).isImage, isTrue);
    expect(all.keys, ['text', 'picture']);
    // Der Server liefert die Daten als JSON.
    expect(jsonDecode(jsonEncode(text.data)), text.data);
  });

  test('durchsichtig ist hell, volles Bild ist ein Zeichen', () async {
    final (:text, all: _) = await run(
      picture(cross, light: const [0, 0, 0, 0]),
    );
    expect(groups(text), [0, 1, 0]);
    final full = await run(picture(['##', '##']));
    expect(boxes(full.text), [
      [0, 0, 8, 8],
    ]);
  });

  test('Punkt und Strich sind verschieden', () async {
    final (:text, all: _) = await run(picture(['##..######..##..######']));
    expect(groups(text), [0, 1, 0, 1]);
  });

  test('Lücken: Zeilen, Wörter, Teile', () async {
    const rows = [
      '##..##......##',
      '..............',
      '..............',
      '##............',
    ];
    final (:text, all: _) = await run(picture(rows));
    expect(text.copy, '?? ?\n?');
    // Mit großer Lücke gehört alles zusammen, was so nah steht.
    final joined = await run(picture(rows), {'source': 'hand', 'gap': 100});
    expect(boxes(joined.text), [
      [0, 0, 24, 16],
      [48, 0, 8, 4],
    ]);
  });

  test('zusammengesetzte Zeichen stehen in Lesereihenfolge', () async {
    // Links ein Zeichen ohne Punkt, rechts eins mit Punkt darüber.
    const rows = ['......##', '........', '##....##', '##....##', '##....##'];
    final (:text, all: _) = await run(picture(rows), {
      'source': 'hand',
      'gap': 60,
    });
    expect(boxes(text), [
      [0, 8, 8, 12],
      [24, 0, 8, 20],
    ]);
    expect(text.copy, '??');
  });

  test('Beispiele der alten App', () async {
    for (final (name, count) in [('dancing_man1', 4), ('dancing_man2', 1)]) {
      final bytes = File(
        '../../test/tools/symbol_tables/symbol_replacer/resources/$name.png',
      ).readAsBytesSync();
      final (:text, all: _) = await run(FileValue('$name.png', bytes), {
        'source': 'hand',
        'same': 80,
      });
      expect(groups(text), hasLength(count), reason: name);
    }
  });

  test('findet die Symboltabelle und liest den Text', () async {
    final file = await written('zamonian', const [
      ['1', '2', null, null, '3'],
      ['4', '1'],
    ]);
    final (:text, :all) = await run(file, const {});
    expect(text.data['table'], 'zamonian');
    expect(text.copy, '12 3\n41');
    final tables = all['tables']! as TableOutput;
    expect(tables.rows, hasLength(5));
    expect(tables.rows.first.first, 'symboltables_zamonian.title');
    final chosen = await run(file, {'source': 'table', 'table': 'zamonian'});
    expect(chosen.text.copy, '12 3\n41');
    expect(chosen.all.keys, isNot(contains('tables')));
  });

  test('Änderungen von Hand', () async {
    Future<String?> text(String letters) async => (await run(picture(cross), {
      'source': 'hand',
      'letters': letters,
    })).text.copy;
    expect(await text(edits(3, texts: {'0': 'A', '1': 'B'})), 'ABA');
    // Zeichen 2 bekommt eine eigene Gruppe, dann kommt es zu Zeichen 1.
    expect(
      await text(
        edits(
          3,
          moves: [
            [2, 2],
          ],
          texts: {'0': 'A', '2': 'C'},
        ),
      ),
      'A?C',
    );
    expect(
      await text(
        edits(
          3,
          moves: [
            [2, 1],
            [9, 0],
          ],
          texts: {'0': 'A', '1': 'B', '7': 'X'},
        ),
      ),
      'ABB',
    );
    // Die Änderungen gehören zu einem anderen Bild.
    expect(
      await text('{"count":3,"bytes":1,"moves":[],"texts":{"0":"A"}}'),
      '???',
    );
    // Eine andere Zahl von Zeichen: Die Nummern passen nicht mehr.
    expect(await text(edits(4, texts: {'0': 'A'})), '???');
  });

  test('rät die Buchstaben über die Sprache', () async {
    // Jeder Buchstabe ein Muster aus 4 mal 6 Kästchen mit vollem Rahmen links.
    const text =
        'DERSCHATZLIEGTUNTERDEMALTENBAUMANDERKIRCHEUNDDUMUSSTDORTEINENSTEINHEBEN'
        'DANNFINDESTDUDIEDOSEMITDEMLOGBUCHUNDKANNSTDICHEINTRAGEN';
    final rows = List.generate(4 * 7, (_) => StringBuffer());
    for (var i = 0; i < 4 * 32; i++) {
      final code = i < text.length ? text.codeUnitAt(i) - 64 : 0;
      for (var y = 0; y < 7; y++) {
        rows[i ~/ 32 * 7 + y].write(
          code == 0 || y == 6
              ? '.....'
              : y == 0
              ? '####.'
              : '#${code >> (y - 1) & 1 == 1 ? '##' : '..'}#.',
        );
      }
    }
    final result = await run(picture([for (final row in rows) '$row']), {
      'source': 'de',
      'same': 100,
    });
    // K kommt zu selten vor, um es von C zu unterscheiden.
    expect(
      result.text.copy!.replaceAll('\n', ''),
      startsWith('DERSCHATZLIEGTUNTERDEMALTENBAUMANDER'),
    );
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('Fehler', () async {
    Future<String> code(
      FileValue file, [
      Map<String, Object?> values = const {},
    ]) async => (await runErr('symbol_replacer', {
      'file': file,
      ...values,
    }, assets: libAssets)).code;
    final file = picture(cross);
    expect(await code(picture(['..'])), 'error_symbol_replacer_empty');
    expect(
      await code(file, {'source': 'table'}),
      'error_symbol_replacer_table',
    );
    expect(
      await code(file, {'source': 'table', 'table': 'nix'}),
      'error_symbol_replacer_table',
    );
    expect(await code(file, {'source': 'de'}), 'error_symbol_replacer_short');
    for (final letters in ['x', '[]', '{"count":"3"}']) {
      expect(
        await code(file, {'letters': letters}),
        'error_symbol_replacer_letters',
      );
    }
    final noise = List.generate(120, (y) => y.isEven ? '#.' * 60 : '.' * 120);
    expect(await code(picture(noise, scale: 2)), 'error_symbol_replacer_noise');
    expect(
      (await runErr('symbol_replacer', {'file': file})).code,
      'error_symbol_replacer_asset',
    );
  });
}
