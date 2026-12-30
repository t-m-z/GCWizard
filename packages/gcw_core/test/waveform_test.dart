import 'dart:math';
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

const _codes = {
  'S': '...',
  'O': '---',
  'E': '.',
  'T': '-',
  'N': '-.',
  '5': '.....',
};

/// Baut eine WAV-Datei aus Werten von -1 bis 1, für alle Kanäle dieselben.
Uint8List wav(
  List<double> samples, {
  int rate = 8000,
  int bits = 16,
  int channels = 1,
  int format = 1,
  int? dataSize,
}) {
  final bytes = bits ~/ 8, size = samples.length * bytes * channels;
  final data = ByteData(44 + size);
  void text(int at, String value) {
    for (final (i, unit) in value.codeUnits.indexed) {
      data.setUint8(at + i, unit);
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + size, Endian.little);
  text(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, format, Endian.little)
    ..setUint16(22, channels, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint16(34, bits, Endian.little);
  text(36, 'data');
  data.setUint32(40, dataSize ?? size, Endian.little);
  var at = 44;
  for (final sample in samples) {
    for (var channel = 0; channel < channels; channel++) {
      final value = (sample * (pow(2, bits - 1) - 1)).round();
      if (format == 3) {
        data.setFloat32(at, sample, Endian.little);
      } else if (bits == 8) {
        data.setUint8(at, value + 128);
      } else if (bits == 16) {
        data.setInt16(at, value, Endian.little);
      } else if (bits == 24) {
        data
          ..setUint16(at, value & 0xFFFF, Endian.little)
          ..setInt8(at + 2, value >> 16);
      } else {
        data.setInt32(at, value, Endian.little);
      }
      at += bytes;
    }
  }
  return data.buffer.asUint8List();
}

/// Morst [text] als Ton. [letter] und [word] sind die Pausen in Punkten.
List<double> morse(
  String text, {
  int dot = 60,
  int rate = 8000,
  int letter = 3,
  int word = 7,
  double loud = 0.6,
  double noise = 0,
  double tone = 600,
}) {
  final random = Random(1);
  final result = <double>[];
  void add(int units, double volume) {
    for (var i = 0; i < units * dot * rate ~/ 1000; i++) {
      result.add(
        volume * sin(2 * pi * tone * result.length / rate) +
            noise * (2 * random.nextDouble() - 1),
      );
    }
  }

  add(5, 0);
  for (final (w, part) in text.split(' ').indexed) {
    if (w > 0) add(word, 0);
    for (final (c, char) in part.split('').indexed) {
      if (c > 0) add(letter, 0);
      for (final (s, sign) in _codes[char]!.split('').indexed) {
        if (s > 0) add(1, 0);
        add(sign == '.' ? 1 : 3, loud);
      }
    }
  }
  add(5, 0);
  return result;
}

void main() {
  Future<Map<String, ToolOutput>> run(
    Uint8List bytes, [
    Map<String, Object?> more = const {},
  ]) async {
    final output = await runOk('waveform', {
      'file': FileValue('a.wav', bytes),
      ...more,
    });
    return {
      for (final (:labelKey, :output) in (output as SectionsOutput).sections)
        labelKey.split('.').last: output,
    };
  }

  Future<String?> text(
    List<double> samples, [
    Map<String, Object?> more = const {},
  ]) async => (await run(wav(samples), more))['text']?.copy;

  test('liest Morsezeichen', () async {
    final result = await run(wav(morse('SOS TEST')));
    expect(result['text']!.copy, 'SOS TEST');
    expect(result['morse']!.copy, '... --- ... | - . ... -');
    expect(result['details']!.copy, contains('60 ms'));
  });

  test('kommt mit Tempo, Rauschen und Lautstärke zurecht', () async {
    for (final dot in [20, 40, 100, 240]) {
      expect(await text(morse('SOS NOTE 55', dot: dot)), 'SOS NOTE 55');
    }
    expect(await text(morse('SOS NOTE', noise: 0.15)), 'SOS NOTE');
    expect(await text(morse('SOS NOTE', loud: 0.01)), 'SOS NOTE');
    expect(await text(morse('SOS NOTE', loud: 1, tone: 200)), 'SOS NOTE');
    // Viele Striche: Der Ton ist länger da als die Stille.
    expect(await text(morse('OTTO OTTO')), 'OTTO OTTO');
  });

  test('gedehnte Pausen trennen Zeichen, nicht Wörter', () async {
    expect(await text(morse('SOS NOTE', letter: 8, word: 20)), 'SOS NOTE');
    expect(
      await text([...morse('SOS NOTE'), ...morse('SOS', word: 40)]),
      'SOS NOTE SOS',
    );
  });

  test('Punktlänge und Schwelle lassen sich vorgeben', () async {
    final samples = morse('TTT');
    expect(await text(samples, {'dot': 60}), 'TTT');
    // Leises Brummen in den Pausen zählt bei niedriger Schwelle als Ton.
    expect(await text(morse('SOS'), {'threshold': 90}), 'SOS');
  });

  test('liest alle Kodierungen gleich', () async {
    final samples = morse('SOS', rate: 11025);
    for (final (bits, format) in [(8, 1), (16, 1), (24, 1), (32, 1), (32, 3)]) {
      final result = await run(
        wav(samples, rate: 11025, bits: bits, format: format, channels: 2),
      );
      expect(result['text']!.copy, 'SOS', reason: '$bits/$format');
      expect(result['details']!.copy, contains('${11025 * 2 * bits / 1000}'));
      final scenes = (result['drawing']! as SceneOutput).scenes;
      expect(scenes.single.shapes, hasLength(2));
    }
  });

  test('zeichnet den Ausschlag', () async {
    final result = await run(
      wav([for (var i = 0; i < 1200; i++) i < 600 ? 0 : (i.isEven ? 0.5 : -1)]),
    );
    final scene = (result['drawing']! as SceneOutput).scenes.single;
    final points = (scene.shapes.single as PainterPolygon).points;
    expect(points, hasLength(1200));
    expect(points[0].$2, 39.5);
    expect(points[599].$2, closeTo(40 - 19.5 - 0.5, 0.01));
    // Der untere Rand läuft zurück.
    expect(points[600].$2, closeTo(79.5, 0.01));
  });

  test('lange Töne stehen in mehreren Zeilen', () async {
    final result = await run(wav(List.filled(8000 * 25, 0)));
    expect((result['drawing']! as SceneOutput).scenes, hasLength(3));
    // Stille ist kein Morsecode.
    expect(result.keys, ['drawing', 'details']);
  });

  test('abgebrochene Aufnahme: falsche Länge im Kopf', () async {
    for (final size in [0, 0xFFFFFFFF]) {
      final result = await run(wav(morse('SOS'), dataSize: size));
      expect(result['text']!.copy, 'SOS');
    }
  });

  test('meldet Dateien, die nicht gehen', () async {
    Future<String> error(List<int> bytes) async => (await runErr('waveform', {
      'file': FileValue('a.wav', Uint8List.fromList(bytes)),
    })).code;
    final good = wav(morse('E'));
    expect(
      await error('ID3\x00aaaaaaaaaaaa'.codeUnits),
      'error_waveform_compressed',
    );
    expect(
      await error('OggS\x00aaaaaaaaaaa'.codeUnits),
      'error_waveform_compressed',
    );
    expect(await error('Hallo'.codeUnits), 'error_waveform_type');
    expect(await error(good.sublist(0, 30)), 'error_waveform_damaged');
    expect(await error(good.sublist(0, 44)), 'error_waveform_damaged');
    expect(await error([...good]..[20] = 2), 'error_waveform_coding');
    expect(await error([...good]..[34] = 12), 'error_waveform_coding');
    expect(await error([...good]..[22] = 0), 'error_waveform_damaged');
  });

  group('gepackter Ton', () {
    final definition = toolDefinitions.firstWhere((d) => d.id == 'waveform');
    final mp3 = Uint8List.fromList('ID3\x00gepackt'.codeUnits);

    test('der Host entpackt ihn einmal, die Datei bleibt', () async {
      final asked = <String>[];
      Future<Uint8List?> decode(Uint8List bytes, String extension) async {
        asked.add(extension);
        return wav(morse('SOS'));
      }

      final file = FileValue('ton.mp3', mp3, mime: 'audio/mpeg');
      Future<Map<String, Object?>> values() =>
          decodeSounds(definition, {'file': file, 'dot': 0}, decode);
      final decoded = (await values())['file']! as FileValue;
      expect(decoded.bytes, same(mp3));
      expect(decoded.name, 'ton.mp3');
      expect((await values())['file'], same(decoded));
      expect(asked, ['mp3']);

      final output = await runOk('waveform', await values()) as SectionsOutput;
      final sections = {for (final s in output.sections) s.labelKey: s.output};
      expect(sections['waveform.text']!.copy, 'SOS');
      final rows = (sections['waveform.details']! as TableOutput).rows;
      expect(
        [for (final row in rows) row.first],
        ['waveform.duration', 'waveform.found_dot', 'waveform.channels'],
      );
    });

    test('ohne Decoder und bei WAV bleibt alles gleich', () async {
      Future<Uint8List?> decode(Uint8List bytes, String extension) async =>
          null;
      final values = await decodeSounds(definition, {
        'file': FileValue('ton.mp3', mp3),
      }, decode);
      expect(
        (await runErr('waveform', values)).code,
        'error_waveform_compressed',
      );
      final plain = FileValue('a.wav', wav(morse('E')));
      final unchanged = await decodeSounds(definition, {
        'file': plain,
      }, (_, _) => fail('WAV braucht keinen Decoder'));
      expect(unchanged['file'], same(plain));
    });

    test('zu große Dateien und andere Felder fasst er nicht an', () async {
      Future<Uint8List?> decode(Uint8List bytes, String extension) =>
          fail('nicht entpacken');
      final big = {'file': FileValue('a.mp3', Uint8List(52428801))};
      expect(await decodeSounds(definition, big, decode), big);
      final hex = toolDefinitions.firstWhere((d) => d.id == 'hex_dump');
      final other = {
        for (final field in hex.body.fields)
          if (field.kind is FileFieldKind) field.id: FileValue('a.mp3', mp3),
      };
      expect(other, isNotEmpty);
      expect(await decodeSounds(hex, other, decode), other);
    });
  });
}
