/// Töne aus `BEEP` und Pausen aus `SLEEP` als WAV-Datei.
library;

import 'dart:math';
import 'dart:typed_data';

import '../sounds/tones.dart';

final class ScriptSound {
  static const _frequency = 880.0;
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
  Uint8List wav() => tonesWav([
    for (final part in _parts.take(_parts.lastIndexWhere((p) => p > 0) + 1))
      (frequencies: [if (part > 0) _frequency], milliseconds: part.abs()),
  ]);
}
