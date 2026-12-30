/// Töne aus `BEEP` und Pausen aus `SLEEP` als WAV-Datei.
library;

import 'dart:math';
import 'dart:typed_data';

final class ScriptSound {
  static const _rate = 22050;
  static const _frequency = 880;
  static const _maxSeconds = 60;

  /// So oft piept ein einzelnes `BEEP` höchstens.
  static const maxBeeps = 20;

  /// Töne und Pausen in Millisekunden; Pausen sind negativ.
  final _parts = <int>[];

  /// Bisherige Länge in Millisekunden.
  int _length = 0;

  bool get isEmpty => !_parts.any((part) => part > 0);

  void _add(int part) {
    _parts.add(part);
    _length += part.abs();
  }

  void beep(int count) {
    for (var i = 0; i < min(count, maxBeeps); i++) {
      if (_length >= _maxSeconds * 1000) return;
      _add(200);
      _add(-150);
    }
  }

  void pause(int milliseconds) {
    final rest = _maxSeconds * 1000 - _length;
    if (rest > 0) _add(-min(milliseconds, rest));
  }

  /// Mono mit 16 Bit. Eine Pause vor dem ersten Ton bleibt erhalten, die nach
  /// dem letzten nicht.
  Uint8List wav() {
    final parts = _parts.sublist(0, _parts.lastIndexWhere((p) => p > 0) + 1);
    final lengths = [for (final part in parts) _rate * part.abs() ~/ 1000];
    final bytes = 2 * lengths.fold<int>(0, (sum, length) => sum + length);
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
      ..setUint32(24, _rate, Endian.little)
      ..setUint32(28, _rate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little);
    tag(36, 'data');
    data.setUint32(40, bytes, Endian.little);

    var offset = 44;
    for (final (i, part) in parts.indexed) {
      final samples = lengths[i];
      if (part > 0) {
        // Weich ein- und ausblenden, sonst knackt es.
        const fade = _rate ~/ 100;
        for (var k = 0; k < samples; k++) {
          final volume = min(1.0, min(k, samples - k) / fade) * 0.5 * 32767;
          data.setInt16(
            offset + 2 * k,
            (sin(2 * pi * _frequency * k / _rate) * volume).round(),
            Endian.little,
          );
        }
      }
      offset += 2 * samples;
    }
    return data.buffer.asUint8List();
  }
}
