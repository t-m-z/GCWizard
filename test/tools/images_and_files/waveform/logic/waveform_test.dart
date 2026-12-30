import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gc_wizard/tools/images_and_files/waveform/logic/waveform_rms_image.dart';

const _MORSE = {'S': '...', 'O': '---', 'E': '.', 'T': '-', 'N': '-.', '5': '.....', '4': '....-', '8': '---..'};

/// samples in [-1, 1] as WAV file
Uint8List _wav(List<double> samples, {int rate = 8000, int bits = 16, int format = 1, int? dataSize}) {
  final bytes = bits ~/ 8;
  final size = samples.length * bytes;
  final data = ByteData(44 + size);
  void text(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      data.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + size, Endian.little);
  text(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, format, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint16(34, bits, Endian.little);
  text(36, 'data');
  data.setUint32(40, dataSize ?? size, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final offset = 44 + i * bytes;
    final value = (samples[i] * (pow(2, bits - 1) - 1)).round();
    switch (bits) {
      case 8:
        data.setUint8(offset, value + 128);
      case 16:
        data.setInt16(offset, value, Endian.little);
      case 24:
        data.setUint16(offset, value & 0xFFFF, Endian.little);
        data.setInt8(offset + 2, value >> 16);
      default:
        data.setInt32(offset, value, Endian.little);
    }
  }
  return data.buffer.asUint8List();
}

/// [letter] and [word] are the lengths of the pauses in dots
List<double> _tone(String text,
    {int dot = 60, int rate = 8000, int letter = 3, int word = 7, double loud = 0.6, double noise = 0}) {
  final random = Random(1);
  final samples = <double>[];
  void add(int units, double volume) {
    for (var i = 0; i < units * dot * rate ~/ 1000; i++) {
      samples.add(volume * sin(2 * pi * 600 * samples.length / rate) + noise * (2 * random.nextDouble() - 1));
    }
  }

  add(5, 0);
  final words = text.split(' ');
  for (var w = 0; w < words.length; w++) {
    if (w > 0) add(word, 0);
    for (var l = 0; l < words[w].length; l++) {
      if (l > 0) add(letter, 0);
      final signs = _MORSE[words[w][l]]!.split('');
      for (var s = 0; s < signs.length; s++) {
        if (s > 0) add(1, 0);
        add(signs[s] == '.' ? 1 : 3, loud);
      }
    }
  }
  add(5, 0);
  return samples;
}

void main() {
  group('waveform.analyzeWav:', () {
    final tests = <String, (String, Uint8List)>{
      'normal': ('SOS NOTE 48', _wav(_tone('SOS NOTE 48'))),
      '44100 Hz': ('SOS NOTE 48', _wav(_tone('SOS NOTE 48', rate: 44100), rate: 44100)),
      'fast': ('SOS NOTE', _wav(_tone('SOS NOTE', dot: 20))),
      'slow': ('SOS NOTE', _wav(_tone('SOS NOTE', dot: 240))),
      'noise': ('SOS NOTE', _wav(_tone('SOS NOTE', noise: 0.15))),
      'quiet': ('SOS NOTE', _wav(_tone('SOS NOTE', loud: 0.01))),
      'more dashes than dots': ('OTTO OTTO', _wav(_tone('OTTO OTTO'))),
      'long pauses': ('SOS NOTE', _wav(_tone('SOS NOTE', letter: 8, word: 20))),
      '8 bit': ('SOS', _wav(_tone('SOS'), bits: 8)),
      '24 bit': ('SOS', _wav(_tone('SOS'), bits: 24)),
      '32 bit': ('SOS', _wav(_tone('SOS'), bits: 32)),
      'interrupted recording, size too large': ('SOS', _wav(_tone('SOS'), dataSize: 0xFFFFFFFF)),
      'interrupted recording, size 0': ('SOS', _wav(_tone('SOS'), dataSize: 0)),
      'silence': ('', _wav(List.filled(8000, 0.0))),
    };

    tests.forEach((name, data) {
      test(name, () async {
        final actual = await analyzeWav(wavBytes: data.$2);
        expect(actual.status, PARSE_STATUS.OK);
        expect(actual.text, data.$1);
      });
    });

    test('24 bit samples', () async {
      final actual = await WavParser.parse(_wav([...List.filled(20, 0.0), -0.5, 0.5], bits: 24));
      expect(actual.channels[0][20], closeTo(-0.5, 0.001));
      expect(actual.channels[0][21], closeTo(0.5, 0.001));
    });

    test('damaged header', () async {
      for (var offset in [22, 24, 34]) {
        final bytes = _wav(_tone('E'));
        ByteData.sublistView(bytes).setUint16(offset, 0, Endian.little);
        final actual = await analyzeWav(wavBytes: bytes);
        expect(actual.status, PARSE_STATUS.ERROR);
      }
    });
  });
}
