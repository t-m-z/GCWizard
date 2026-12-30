// JAB Code: erzeugen und lesen. Die Bilder in fixtures/jab_code stammen aus der
// alten App, `four_colors` und `eight_colors` hat sie selbst erzeugt.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/images/jab_code/logic/jab_code.dart';
import 'package:gcw_core/tools/images/jab_code/logic/jab_text.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _wikipedia =
    'Welcome to Wikipedia, the free encyclopedia that anyone can edit.';

FileValue _fixture(String name) =>
    FileValue(name, File('test/fixtures/jab_code/$name').readAsBytesSync());

Future<({String key, String text})> _read(FileValue file) async {
  final output = await runOk('jab_code', {'mode': 'decode', 'file': file});
  final (:labelKey, output: content) =
      (output as SectionsOutput).sections.single;
  return (key: labelKey, text: content.display);
}

Map<String, Object?> _encode(
  String input, {
  String colors = '8',
  int level = 3,
  int size = 12,
}) => {
  'mode': 'encode',
  'input': input,
  'colors': colors,
  'level': level,
  'module_size': size,
};

Future<FileValue> _write(Map<String, Object?> values) async {
  final sections = (await runOk('jab_code', values) as SectionsOutput).sections;
  return FileValue('code.png', (sections.first.output as BinaryOutput).bytes);
}

Samples _pixels(FileValue file) =>
    imageSamples((readImage(file) as Ok<Picture>).value, channels: 4);

/// Zeichnet [code] mit 6 Punkten je Feld und zwei Feldern Rand.
Samples _draw(JabModules code) => _pixels(
  cellsPng(
    'code.png',
    code.width,
    code.height,
    code.modules,
    code.colors,
    scale: 6,
    border: 12,
  ),
);

void main() {
  test('liest Bilder der alten App', () async {
    for (final (name, text) in [
      ('four_colors.png', 'GC Wizard'),
      ('eight_colors.png', 'GC Wizard'),
      ('wikipedia.png', _wikipedia),
      ('wikipedia.jpg', _wikipedia),
      ('photo.jpg', _wikipedia),
    ]) {
      expect(await _read(_fixture(name)), (
        key: 'jab_code.content',
        text: text,
      ), reason: name);
    }
  });

  test('erzeugt dieselben Felder wie die alte App', () async {
    for (final (name, colors) in [
      ('four_colors.png', '4'),
      ('eight_colors.png', '8'),
    ]) {
      final old = _pixels(_fixture(name));
      final now = _pixels(await _write(_encode('GC Wizard', colors: colors)));
      expect(now.width, old.width + 48);
      for (var y = 0; y < old.height; y++) {
        final from = ((y + 24) * now.width + 24) * 4;
        expect(
          Uint8List.sublistView(now.data, from, from + old.width * 4),
          Uint8List.sublistView(
            old.data,
            y * old.width * 4,
            (y + 1) * old.width * 4,
          ),
        );
      }
    }
  });

  test('liest, was es erzeugt', () async {
    for (final values in [
      _encode('A', size: 1),
      _encode('N 52° 12.345 E 013° 24.567', colors: '4', size: 1),
      _encode('Hallo, Welt. Wie: geht es?\r\nGut\rso\n', level: 7, size: 2),
      _encode('#*+<=>[\\]^_`{|}~\t§ÄÖÜßäöü €', level: 10, size: 3),
      _encode('Größe € 日本 😀', colors: '4', level: 1, size: 5),
      _encode('Viel Text. ' * 60, level: 5, size: 4),
    ]) {
      expect((await _read(await _write(values))).text, values['input']);
    }
  });

  group('Code aus mehreren Symbolen', () {
    final text = 'Zwei Teile, mit viel Text. ' * 12;
    JabModules encode(int colors, List<JabSymbolShape> shapes) =>
        jabEncode(jabBytes(text), colors: colors, level: 3, shapes: shapes)!;

    test('Kreuz und Reihe', () {
      for (final colors in [4, 8]) {
        for (final shapes in [
          [for (var i = 0; i < 5; i++) (position: i, versionX: 5, versionY: 5)],
          [
            (position: 0, versionX: 4, versionY: 9),
            (position: 3, versionX: 7, versionY: 9),
            (position: 2, versionX: 4, versionY: 6),
          ],
        ]) {
          final picture = _draw(encode(colors, shapes));
          final content = jabDecode(
            picture.width,
            picture.height,
            picture.data,
          )!;
          expect(content.complete, isTrue);
          expect(jabText(content.bytes), text);
        }
      }
    });

    test('ein fehlendes Teilsymbol heißt unvollständig', () async {
      final code = encode(8, [
        (position: 0, versionX: 6, versionY: 6),
        (position: 4, versionX: 6, versionY: 6),
      ]);
      final cut = [
        for (final (i, module) in code.modules.indexed)
          i % code.width < code.width ~/ 2 ? module : 0,
      ];
      final read = await _read(
        cellsPng(
          'code.png',
          code.width,
          code.height,
          cut,
          code.colors,
          scale: 6,
          border: 12,
        ),
      );
      expect(read.key, 'jab_code.content_partial');
      expect(read.text, isNotEmpty);
      expect(text, startsWith(read.text));
    });
  });

  test('Zeichensatz: ein Byte je Zeichen, sonst UTF-8', () {
    expect(jabBytes('Größe €'), latin1.encode('Größe ¤'));
    expect(jabBytes('日'), utf8.encode('日'));
    for (final text in ['Ã¤', '¤', 'é', 'Ł', '€¤']) {
      expect(jabText(jabBytes(text)), text);
    }
  });

  test('zu langer Text ist ein Fehler', () async {
    for (final length in [8000, 20000]) {
      final error = await runErr('jab_code', _encode('Ab1' * length));
      expect(error.code, 'error_jab_code_length');
    }
  });

  test('ein Bild ohne Code ist ein Fehler', () async {
    for (final colors in [1, 3]) {
      final error = await runErr('jab_code', {
        'mode': 'decode',
        'file': cellsPng(
          'leer.png',
          20,
          20,
          [for (var i = 0; i < 400; i++) i * i ~/ 7 % colors],
          [0xFFFFFF, 0xFF0000, 0x00FFFF],
          scale: 10,
        ),
      });
      expect(error.code, 'error_jab_code_nothing');
    }
  });
}
