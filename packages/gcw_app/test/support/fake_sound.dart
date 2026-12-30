// Ein Port, der nichts abspielt und jeden Aufruf aufschreibt.
import 'dart:async';
import 'dart:typed_data';

import 'package:gcw_app/src/sounds.dart';

final class FakeSound implements SoundPort {
  /// Die Aufrufe der Reihe nach, z. B. `play 44 audio/wav`.
  final calls = <String>[];

  /// `true` = das Gerät kann den Ton nicht abspielen.
  bool broken = false;

  /// Hält das Laden an, bis der Test ihn abschließt.
  Completer<void>? loading;

  final positions = StreamController<Duration>.broadcast(sync: true);
  final lengths = StreamController<Duration>.broadcast(sync: true);
  final ends = StreamController<void>.broadcast(sync: true);

  @override
  Future<void> play(Uint8List bytes, {String? mime}) async {
    calls.add('play ${bytes.length} $mime');
    await loading?.future;
    if (broken) throw StateError('unbekannter Ton');
  }

  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> resume() async => calls.add('resume');
  @override
  Future<void> seek(Duration position) async =>
      calls.add('seek ${position.inMilliseconds}');
  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Stream<Duration> get position => positions.stream;
  @override
  Stream<Duration> get length => lengths.stream;
  @override
  Stream<void> get finished => ends.stream;
}
