// Bild spiegeln und drehen: Logik, Formate, Fehler. Die Bilder entstehen im Test.
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// 3 × 2 Pixel, jeder mit eigenem Rotwert 10, 20, … 60.
img.Image sample() {
  final image = img.Image(width: 3, height: 2);
  for (final p in image) {
    p.setRgb((p.y * 3 + p.x + 1) * 10, 0, 0);
  }
  return image;
}

FileValue file(Uint8List bytes, [String name = 'foto.png']) =>
    FileValue(name, bytes);

Future<BinaryOutput> run(
  FileValue file, {
  bool horizontal = false,
  bool vertical = false,
  String rotate = '0',
}) async => await runOk('image_fliprotate', {
  'file': file,
  'horizontal': horizontal,
  'vertical': vertical,
  'rotate': rotate,
}) as BinaryOutput;

/// Rotwerte zeilenweise, geteilt durch 10.
List<List<int>> reds(img.Image image) => [
  for (var y = 0; y < image.height; y++)
    [for (var x = 0; x < image.width; x++) image.getPixel(x, y).r ~/ 10],
];

void main() {
  final png = img.encodePng(sample());

  test('Spiegeln und Drehen, erst spiegeln, dann drehen', () async {
    final cases = {
      (false, false, '0'): [
        [1, 2, 3],
        [4, 5, 6],
      ],
      (true, false, '0'): [
        [3, 2, 1],
        [6, 5, 4],
      ],
      (false, true, '0'): [
        [4, 5, 6],
        [1, 2, 3],
      ],
      (false, false, '90'): [
        [4, 1],
        [5, 2],
        [6, 3],
      ],
      (false, false, '180'): [
        [6, 5, 4],
        [3, 2, 1],
      ],
      (false, false, '270'): [
        [3, 6],
        [2, 5],
        [1, 4],
      ],
      (true, false, '90'): [
        [6, 3],
        [5, 2],
        [4, 1],
      ],
      (true, true, '180'): [
        [1, 2, 3],
        [4, 5, 6],
      ],
    };
    for (final MapEntry(key: (h, v, r), value: expected) in cases.entries) {
      final out = await run(file(png), horizontal: h, vertical: v, rotate: r);
      expect(reds(img.decodePng(out.bytes)!), expected, reason: '$h $v $r');
    }
  });

  test('Ausgabe ist ein PNG mit eigenem Namen', () async {
    final out = await run(file(img.encodeJpg(sample()), 'mein.foto.JPG'));
    expect(out.mime, 'image/png');
    expect(out.name, 'mein.foto-fliprotate.png');
    expect(out.isImage, isTrue);
  });

  test('jedes Format der alten App ist lesbar', () async {
    final files = {
      'jpg': img.encodeJpg(sample()),
      'gif': img.encodeGif(sample()),
      'bmp': img.encodeBmp(sample()),
      'tif': img.encodeTiff(sample()),
      'webp': img.encodeWebP(sample()),
    };
    for (final MapEntry(key: ext, value: bytes) in files.entries) {
      final out = await run(file(bytes, 'a.$ext'), rotate: '90');
      final image = img.decodePng(out.bytes)!;
      expect((image.width, image.height), (2, 3), reason: ext);
    }
  });

  test('ein Foto steht schon richtig herum (EXIF)', () async {
    final photo = sample()..exif.imageIfd.orientation = 6;
    final out = await run(file(img.encodeJpg(photo), 'a.jpg'));
    final image = img.decodePng(out.bytes)!;
    expect((image.width, image.height), (2, 3));
  });

  test('Animationen behalten Bilder, Dauer und genaue Farben', () async {
    final first = sample()..frameDuration = 100;
    final second = sample()..frameDuration = 250;
    second.getPixel(0, 0).setRgb(0, 0, 250);
    first
      ..addFrame(second)
      ..frameType = img.FrameType.animation;
    final gif = img.encodeGif(first);
    final before = img.decodeGif(gif)!;
    final after = img.decodePng(
      (await run(file(gif, 'a.gif'), horizontal: true)).bytes,
    )!;
    expect(after.numFrames, 2);
    for (var i = 0; i < 2; i++) {
      final (a, b) = (before.frames[i], after.frames[i]);
      expect(b.frameDuration, a.frameDuration);
      for (final p in b) {
        final q = a.getPixel(a.width - 1 - p.x, p.y);
        expect((p.r, p.g, p.b), (q.r, q.g, q.b));
      }
    }
  });

  test('eine sehr lange Pause wird die längste, die PNG kennt', () async {
    final first = sample()..frameDuration = 300000;
    first
      ..addFrame(sample()..frameDuration = 100)
      ..frameType = img.FrameType.animation;
    final out = await run(file(img.encodeGif(first), 'a.gif'));
    expect(
      [for (final f in img.decodePng(out.bytes)!.frames) f.frameDuration],
      [65535, 100],
    );
  });

  test('falscher Inhalt und beschädigte Bilder sind Fehler', () async {
    Future<String> code(List<int> bytes) async => (await runErr(
      'image_fliprotate',
      {'file': file(Uint8List.fromList(bytes))},
    )).code;
    expect(await code('Hallo Welt'.codeUnits), 'error_file_type');
    expect(await code([]), 'error_file_type');
    expect(await code(png.sublist(0, 40)), 'error_image_damaged');
  });
}
