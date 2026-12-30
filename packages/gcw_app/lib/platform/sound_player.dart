/// Töne abspielen. Einzige Datei, die `audioplayers` kennt (Wrapper-Pflicht,
/// Q4); alle anderen nutzen `AppServices.sounds`.
library;

import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

import '../src/sounds.dart';

final class PlatformSound implements SoundPort {
  PlatformSound();

  /// Ein Spieler genügt. Er entsteht erst mit dem ersten Ton.
  late final _player = AudioPlayer();

  @override
  Future<void> play(Uint8List bytes, {String? mime}) =>
      _player.play(BytesSource(bytes, mimeType: mime));

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  // Einen Fehler beim Laden meldet schon [play]; hier käme er noch einmal.
  @override
  Stream<Duration> get position =>
      _player.onPositionChanged.handleError((Object _) {});

  @override
  Stream<Duration> get length =>
      _player.onDurationChanged.handleError((Object _) {});

  @override
  Stream<void> get finished =>
      _player.onPlayerComplete.handleError((Object _) {});
}
