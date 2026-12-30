/// Töne abspielen (ARCH-005): der Port zur Plattform und der eine Spieler der
/// App. Startet ein Ton, endet der vorige.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

/// Das Paket steckt hinter dieser Schnittstelle (Q4). Die App nutzt
/// `PlatformSound` (`platform/sound_player.dart`), Tests einen eigenen Port.
abstract interface class SoundPort {
  /// Beginnt von vorn. Wirft, wenn das Gerät den Ton nicht abspielen kann.
  Future<void> play(Uint8List bytes, {String? mime});
  Future<void> pause();
  Future<void> resume();
  Future<void> seek(Duration position);
  Future<void> stop();

  Stream<Duration> get position;
  Stream<Duration> get length;
  Stream<void> get finished;
}

/// Kein Ton: Jeder Versuch scheitert.
final class UnwiredSound implements SoundPort {
  const UnwiredSound();

  @override
  Future<void> play(Uint8List bytes, {String? mime}) =>
      throw UnsupportedError('SoundPort');
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> stop() async {}
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Stream<Duration> get length => const Stream.empty();
  @override
  Stream<void> get finished => const Stream.empty();
}

/// Lässt sich [file] als Ton abspielen? MIDI enthält Noten statt Ton.
bool isPlayable(FileValue file) {
  final mime = file.mime ?? '';
  return mime.startsWith('audio/') && !mime.contains('midi');
}

enum SoundPhase { stopped, loading, playing, paused, failed }

/// Was gerade zu hören ist. Wer abspielt, gibt sich mit einem `owner` zu
/// erkennen und fragt damit nach dem Stand seines Tons.
final class Sounds extends ChangeNotifier {
  Sounds(this._port);

  final SoundPort _port;
  bool _listening = false;
  Object? _owner;
  SoundPhase _phase = SoundPhase.stopped;
  Duration _position = Duration.zero;
  Duration? _length;

  SoundPhase phaseOf(Object owner) =>
      _owner == owner ? _phase : SoundPhase.stopped;
  Duration positionOf(Object owner) =>
      _owner == owner ? _position : Duration.zero;
  Duration? lengthOf(Object owner) => _owner == owner ? _length : null;

  Future<void> play(Object owner, FileValue file) async {
    _listen();
    if (phaseOf(owner) == SoundPhase.paused) {
      _set(SoundPhase.playing);
      return _guard(owner, _port.resume);
    }
    _owner = owner;
    _position = Duration.zero;
    _length = null;
    _set(SoundPhase.loading);
    // Der Browser hält einen Ton ohne Angabe für MP3.
    final mime = soundMimeOf(file);
    await _guard(owner, () => _port.play(file.bytes, mime: mime));
    if (_owner == owner) {
      if (_phase == SoundPhase.loading) _set(SoundPhase.playing);
    } else if (_owner == null) {
      // Beim Laden schon beendet.
      await _port.stop();
    }
  }

  Future<void> pause(Object owner) async {
    if (phaseOf(owner) != SoundPhase.playing) return;
    _set(SoundPhase.paused);
    await _guard(owner, _port.pause);
  }

  Future<void> seek(Object owner, Duration position) async {
    if (_owner != owner) return;
    _position = position;
    notifyListeners();
    await _guard(owner, () => _port.seek(position));
  }

  Future<void> stop(Object owner) async {
    if (_owner != owner) return;
    _owner = null;
    _set(SoundPhase.stopped);
    try {
      await _port.stop();
    } on Object {
      // Zu hören ist nichts mehr; dem Nutzer hilft eine Meldung nicht.
    }
  }

  Future<void> _guard(Object owner, Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Welche Fehler kommen, hängt vom Gerät ab.
      if (_owner == owner) _set(SoundPhase.failed);
    }
  }

  void _set(SoundPhase phase) {
    _phase = phase;
    notifyListeners();
  }

  /// Erst beim ersten Ton: Vorher braucht die App das Paket nicht.
  void _listen() {
    if (_listening) return;
    _listening = true;
    _port.position.listen((position) {
      if (_phase != SoundPhase.playing) return;
      _position = position;
      notifyListeners();
    });
    _port.length.listen((length) {
      _length = length > Duration.zero ? length : null;
      notifyListeners();
    });
    _port.finished.listen((_) {
      if (_phase != SoundPhase.playing && _phase != SoundPhase.loading) return;
      _owner = null;
      _set(SoundPhase.stopped);
    });
  }
}
