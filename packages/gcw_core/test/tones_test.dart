// Berechnete Töne: Länge, Tonhöhe, Pausen, Lautstärke.
import 'dart:math';
import 'dart:typed_data';

import 'package:gcw_core/domain/sounds/tones.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tools/science/dtmf/run.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

List<int> _samples(Uint8List wav) {
  final data = ByteData.sublistView(wav);
  return [
    for (var i = 44; i < wav.length; i += 2) data.getInt16(i, Endian.little),
  ];
}

/// Wie stark [frequency] in [samples] vorkommt (Goertzel).
double _strength(List<int> samples, double frequency, int rate) {
  var re = 0.0, im = 0.0;
  for (final (k, sample) in samples.indexed) {
    re += sample * cos(2 * pi * frequency * k / rate);
    im += sample * sin(2 * pi * frequency * k / rate);
  }
  return 2 * sqrt(re * re + im * im) / samples.length;
}

void main() {
  test('DTMF: je Taste ihre zwei Frequenzen, dazwischen Stille', () async {
    const low = [697.0, 770.0, 852.0, 941.0];
    const high = [1209.0, 1336.0, 1477.0, 1633.0];
    const keys = '123A456B789C*0#D';
    for (final (mode, input) in [
      ('encode', keys),
      ('decode', [for (final k in keys.split('')) _pair(k)].join(' ')),
    ]) {
      final output = await runOk('dtmf', {'mode': mode, 'input': input});
      final sound = (output as SectionsOutput).sections.last.output;
      expect((sound as BinaryOutput).mime, 'audio/wav');
      final samples = _samples(sound.bytes);
      expect(samples, hasLength(16 * 1920));
      for (var i = 0; i < 16; i++) {
        final tone = samples.sublist(i * 1920, i * 1920 + 1280);
        for (final (k, frequency) in [...low, ...high].indexed) {
          final wanted = k == i ~/ 4 || k == 4 + i % 4;
          expect(
            _strength(tone, frequency, 8000),
            wanted ? greaterThan(6000) : lessThan(1500),
          );
        }
        expect(samples.sublist(i * 1920 + 1280, i * 1920 + 1920).toSet(), {0});
      }
    }
  });

  test('DTMF ohne Tasten oder mit sehr vielen bleibt Text', () async {
    for (final input in ['', 'xyz', '1' * (DtmfTool.maxPlayed + 1)]) {
      expect(
        await runOk('dtmf', {'mode': 'encode', 'input': input}),
        isA<TextOutput>(),
      );
    }
  });

  test('Saite: Tonhöhe stimmt, klingt aus, übersteuert nicht', () {
    for (final frequency in [27.5, 440.0, 12543.85]) {
      final samples = _samples(pluckedWav(frequency));
      final main = _strength(samples, frequency, 44100);
      expect(
        main,
        greaterThan(2 * _strength(samples, frequency * 1.06, 44100)),
      );
      int peak(List<int> part) => part.map((s) => s.abs()).reduce(max);
      expect(peak(samples), inInclusiveRange(10000, 32000));
      expect(peak(samples.sublist(55000)), lessThan(peak(samples) / 3));
    }
  });
}

String _pair(String key) {
  final index = '123A456B789C*0#D'.indexOf(key);
  return '${[697, 770, 852, 941][index ~/ 4]} '
      '${[1209, 1336, 1477, 1633][index % 4]}';
}
