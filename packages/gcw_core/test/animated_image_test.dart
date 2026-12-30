/// Animierte Bilder zerlegen und zusammensetzen, Morsecode lesen und schreiben.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:gcw_core/domain/animations/animation.dart';
import 'package:gcw_core/domain/files/file_type.dart';
import 'package:gcw_core/domain/images/image_file.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/images/animated_image_morse_code/logic/blinking.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

FileValue _resource(String name) =>
    FileValue(name, File('test/resources/animations/$name').readAsBytesSync());

/// Ein einfarbiges Bild.
FileValue _plain(int color, {int width = 4, int height = 4}) => cellsPng(
  'a.png',
  width,
  height,
  List.filled(width * height, 0),
  [color],
  scale: 1,
);

/// Dauer, Wiederholungen und Farbe links oben je Einzelbild, wie ein Browser
/// die Datei liest.
Future<Animation> _read(ToolOutput output) async {
  final file = switch (output) {
    BinaryOutput(:final bytes) => bytes,
    SectionsOutput(:final sections) =>
      (sections.first.output as BinaryOutput).bytes,
    _ => throw StateError('$output'),
  };
  final read = await readAnimation(FileValue('a.gif', file), RunContext());
  return (read as Ok<Animation>).value;
}

int _color(Animation animation, int frame) {
  final data = animation.images[animation.frames[frame].image].data;
  return data[0] << 16 | data[1] << 8 | data[2];
}

Map<String, List<List<String>>> _tables(ToolOutput output) => {
  for (final (:labelKey, :output) in (output as SectionsOutput).sections)
    if (output is TableOutput) labelKey: output.rows,
};

String _text(ToolOutput output, String key) => (output as SectionsOutput)
    .sections
    .firstWhere((s) => s.labelKey == key)
    .output
    .display;

void main() {
  const red = 0xFF0000, green = 0x00FF00, blue = 0x0000FF;

  group('animated_image', () {
    test('zerlegt ein GIF', () async {
      final output = await runOk('animated_image', {
        'mode': 'decode',
        'file': _resource('bibliothek.gif'),
      });
      final tables = _tables(output);
      expect(tables['animated_image.overview'], [
        ['animated_image.frames', '63'],
        ['animated_image.images', '3'],
        ['animated_image.sum', isNot('0')],
        ['animated_image.loops', '∞'],
      ]);
      expect(tables['animated_image.table'], hasLength(63));
      final zip = (output as SectionsOutput).sections.last.output;
      final bytes = (zip as BinaryOutput).bytes;
      expect(archiveContent(bytes, fileTypeOf(bytes))!.map((f) => f.name), [
        '1.png',
        '2.png',
        '3.png',
      ]);
    });

    test('setzt Bilder zusammen, Farben und Zeiten bleiben', () async {
      final read = await _read(
        await runOk('animated_image', {
          'mode': 'encode',
          'file': _plain(red),
          'file2': _plain(green),
          'file3': _plain(blue),
          'sequence': '1:400 2, 3:1000;3:200 1:33 2:33 1:34',
          'duration': 250,
          'loops': 3,
        }),
      );
      expect(read.loops, 3);
      expect(
        [for (var i = 0; i < read.frames.length; i++) _color(read, i)],
        [red, green, blue, red, green, red],
      );
      // Hundertstel; die Summe stimmt trotzdem.
      expect(read.frames.map((f) => f.duration), [400, 250, 1200, 30, 40, 30]);
    });

    test('vor und zurück, Gesamtdauer, einmal', () async {
      final read = await _read(
        await runOk('animated_image', {
          'mode': 'encode',
          'file': _plain(red),
          'file2': _plain(green),
          'file3': _plain(blue),
          'back': true,
          'total': 1000,
          'loops': 1,
        }),
      );
      expect(read.loops, 1);
      expect(
        [for (var i = 0; i < read.frames.length; i++) _color(read, i)],
        [red, green, blue, green, red],
      );
      expect(read.frames.map((f) => f.duration), everyElement(200));
    });

    test('Bilder aus einem ZIP, nach Nummern sortiert', () async {
      final read = await _read(
        await runOk('animated_image', {
          'mode': 'encode',
          'file': FileValue(
            'a.zip',
            zipFiles([
              (name: 'bild10.png', bytes: _plain(blue).bytes),
              (name: 'lies.txt', bytes: Uint8List.fromList([65, 66])),
              (name: 'bild2.png', bytes: _plain(red).bytes),
            ]),
          ),
        }),
      );
      expect([_color(read, 0), _color(read, 1)], [red, blue]);
    });

    test('verschieden große Bilder stehen in der Mitte', () async {
      final read = await _read(
        await runOk('animated_image', {
          'mode': 'encode',
          'file': _plain(red, width: 10, height: 4),
          'file2': _plain(green),
          'scale': 200,
        }),
      );
      final image = read.images[read.frames[1].image];
      expect((image.width, image.height), (20, 8));
      expect(_color(read, 1), 0xFFFFFF);
      expect(image.data.sublist(6 * 3, 6 * 3 + 3), [0, 255, 0]);
    });

    test('viele Farben werden gerastert, nicht verfälscht', () async {
      final data = Uint8List(64 * 64 * 3);
      for (var i = 0; i < 64 * 64; i++) {
        data[i * 3] = i % 64 * 4;
        data[i * 3 + 1] = i ~/ 64 * 4;
        data[i * 3 + 2] = 128;
      }
      final photo = samplesPng('a.png', (
        width: 64,
        height: 64,
        channels: 3,
        data: data,
      ));
      final read = await _read(
        await runOk('animated_image', {'mode': 'encode', 'file': photo}),
      );
      final result = read.images.single.data;
      var difference = 0;
      for (var i = 0; i < data.length; i++) {
        difference += (data[i] - result[i]).abs();
      }
      expect(difference / data.length, lessThan(12));
    });

    test('meldet falsche Eingaben', () async {
      final file = _plain(red);
      Future<String> error(Map<String, Object?> values) async => (await runErr(
        'animated_image',
        {'mode': 'encode', 'file': file, ...values},
      )).code;
      expect(await error({'sequence': '1 2'}), 'error_animation_sequence');
      expect(await error({'sequence': '0'}), 'error_animation_sequence');
      expect(await error({'sequence': '1:x'}), 'error_animation_sequence');
      expect(await error({'file': zipOf('a.txt')}), 'error_animation_no_image');
      expect(
        await error({
          'file': _plain(red, width: 3000, height: 3000),
          'scale': 400,
        }),
        'error_animation_size',
      );
    });
  });

  group('animated_image_morse_code', () {
    Future<ToolOutput> decode(FileValue file, [String signals = '']) => runOk(
      'animated_image_morse_code',
      {'mode': 'decode', 'file': file, 'signals': signals},
    );

    for (final (name, signals, text, morse) in [
      (
        'bibliothek.gif',
        '2 3',
        'BUECHERWURM',
        '-... ..- . -.-. .... . .-. .-- ..- .-. --',
      ),
      ('bibliothek.gif', '', 'BUECHERWURM', null),
      ('rudifettig.gif', '2', 'CEMF9T', '-.-. . -- ..-. ----. -'),
      ('rudifettig.gif', '', 'CEMF9T', null),
    ]) {
      test('$name „$signals“', () async {
        final output = await decode(_resource(name), signals);
        expect(_text(output, 'animated_image_morse_code.text'), text);
        if (morse != null) {
          expect(_text(output, 'animated_image_morse_code.morse'), morse);
        }
      });
    }

    test('liest, was es schreibt', () async {
      for (final text in [
        'SOS',
        'N 51 12.345',
        'E',
        'OM',
        'EE',
        'HALLO WELT',
        'M M',
        'E E',
        'EISHT 5 0',
      ]) {
        final output = await runOk('animated_image_morse_code', {
          'mode': 'encode',
          'text': text,
          'dot': 100,
        });
        final file = (output as SectionsOutput).sections.first.output;
        final back = await decode(
          FileValue('a.gif', (file as BinaryOutput).bytes),
        );
        expect(_text(back, 'animated_image_morse_code.text'), text);
      }
    });

    test('eigene Bilder, Anfang und Ende', () async {
      final output = await runOk('animated_image_morse_code', {
        'mode': 'encode',
        'text': 'a',
        'on': _plain(red),
        'off': _plain(blue),
        'more': _plain(green),
        'start': '3:900 2',
        'end': '3',
      });
      final read = await _read(output);
      expect(
        [for (var i = 0; i < read.frames.length; i++) _color(read, i)],
        [green, blue, red, blue, red, green],
      );
      expect(read.frames.map((f) => f.duration), [
        900,
        400,
        400,
        400,
        1200,
        400,
      ]);
    });

    test('Längen wie in der alten App', () {
      List<Signal> signals(List<int> on, List<int> off) => [
        for (final duration in on) (on: true, duration: duration),
        for (final duration in off) (on: false, duration: duration),
      ];
      expect(
        levelsOf(
          signals(
            [400, 400, 400, 1000, 1000, 1000],
            [400, 400, 400, 1000, 1000, 1000, 1000, 1500, 1500],
          ),
        ),
        (dash: 700, letter: 700, word: 1250),
      );
      expect(
        levelsOf(
          signals(
            [380, 400, 1050, 420, 950, 1000],
            [1500, 1500, 400, 380, 950, 1020, 420, 1000, 1000],
          ),
        ),
        (dash: 685, letter: 685, word: 1260),
      );
      expect(levelsOf(signals([400], [400])), (
        dash: 400,
        letter: 400,
        word: 400,
      ));
      // Eine etwas längere Pause trennt Zeichen, keine Wörter.
      expect(levelsOf(signals([400], [400, 600])), (
        dash: 400,
        letter: 500,
        word: 600,
      ));
    });

    test('meldet falsche Eingaben', () async {
      expect(
        (await runErr('animated_image_morse_code', {
          'mode': 'encode',
          'text': '~',
        })).code,
        'error_animated_image_morse_code_text',
      );
      expect(
        (await runErr('animated_image_morse_code', {
          'mode': 'decode',
          'file': _plain(red),
        })).code,
        'error_animated_image_morse_code_still',
      );
      expect(
        (await runErr('animated_image_morse_code', {
          'mode': 'decode',
          'file': _resource('bibliothek.gif'),
          'signals': '4',
        })).code,
        'error_animation_sequence',
      );
    });
  });
}

/// Ein Archiv mit einer Textdatei.
FileValue zipOf(String name) => FileValue(
  'a.zip',
  zipFiles([
    (name: name, bytes: Uint8List.fromList([65, 66])),
  ]),
);
