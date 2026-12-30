/// Töne berechnen und als WAV-Datei ausgeben.
library;

import 'dart:math';
import 'dart:typed_data';

/// Ein Klang aus [frequencies] (Hz) mit [milliseconds] Länge; ohne Frequenzen
/// eine Pause.
typedef Tone = ({List<double> frequencies, int milliseconds});

/// [tones] nacheinander, mono mit 16 Bit und [rate] Messwerten je Sekunde.
Uint8List tonesWav(List<Tone> tones, {int rate = 22050}) {
  final lengths = [for (final tone in tones) rate * tone.milliseconds ~/ 1000];
  final samples = Int16List(lengths.fold(0, (sum, length) => sum + length));
  // Weich ein- und ausblenden, sonst knackt es.
  final fade = rate ~/ 100;
  var start = 0;
  for (final (i, tone) in tones.indexed) {
    final length = lengths[i];
    for (final frequency in tone.frequencies) {
      final step = 2 * pi * frequency / rate;
      for (var k = 0; k < length; k++) {
        final volume = min(1.0, min(k, length - k) / fade);
        samples[start +
            k] += (sin(step * k) * volume * 16383.5 / tone.frequencies.length)
            .round();
      }
    }
    start += length;
  }
  return wavFile(samples, rate);
}

/// Eine angeschlagene Saite mit [frequency]: Sie klingt aus, die Obertöne
/// schneller als der Grundton.
Uint8List pluckedWav(double frequency, {int milliseconds = 1500}) {
  const rate = 44100;
  final length = rate * milliseconds ~/ 1000;
  final samples = Int16List(length);
  const fade = rate ~/ 200;
  for (var overtone = 1; overtone <= 5; overtone++) {
    final pitch = frequency * overtone;
    // Höheres kann die Datei nicht darstellen.
    if (pitch >= rate / 2) break;
    final step = 2 * pi * pitch / rate;
    final loudness = 16383.5 * pow(0.5, overtone - 1);
    for (var k = 0; k < length; k++) {
      final volume =
          min(1.0, min(k, length - k) / fade) * exp(-2 * overtone * k / rate);
      samples[k] += (sin(step * k) * volume * loudness).round();
    }
  }
  return wavFile(samples, rate);
}

/// WAV-Datei aus [samples], mono mit 16 Bit.
Uint8List wavFile(Int16List samples, int rate) {
  final bytes = 2 * samples.length;
  final data = ByteData(44 + bytes);
  void tag(int offset, String text) {
    for (var i = 0; i < 4; i++) {
      data.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  data.setUint32(4, 36 + bytes, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  tag(36, 'data');
  data.setUint32(40, bytes, Endian.little);
  for (final (i, sample) in samples.indexed) {
    data.setInt16(44 + 2 * i, sample, Endian.little);
  }
  return data.buffer.asUint8List();
}
