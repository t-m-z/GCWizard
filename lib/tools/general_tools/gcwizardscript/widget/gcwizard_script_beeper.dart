import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:gc_wizard/tools/general_tools/gcwizardscript/logic/gcwizard_script.dart';

class GCWizardScriptBeeper {
  static const int _MAX_QUEUE = 50;
  static const int _PAUSE_MS = 150;

  final AudioPlayer _player = AudioPlayer();
  final Queue<GCWizardScriptBeep> _queue = Queue<GCWizardScriptBeep>();
  final Map<String, Uint8List> _cache = {};
  bool _running = false;
  bool _disposed = false;

  void enqueue(GCWizardScriptBeep beep) {
    if (_disposed) return;
    if (_queue.length < _MAX_QUEUE) _queue.add(beep);
    if (!_running) _run();
  }

  void stop() {
    _queue.clear();
    if (!_disposed) _player.stop();
  }

  void dispose() {
    _disposed = true;
    _queue.clear();
    _player.dispose();
  }

  Future<void> _run() async {
    _running = true;
    try {
      while (_queue.isNotEmpty && !_disposed) {
        var beep = _queue.removeFirst();
        if (beep.isPause) {
          await Future<void>.delayed(Duration(milliseconds: beep.pause));
          continue;
        }
        var wav = _cache.putIfAbsent(
            '${beep.frequency}/${beep.duration}', () => _sineWav(beep.frequency, beep.duration));
        for (int i = 0; i < beep.count && !_disposed; i++) {
          await _player.play(BytesSource(wav, mimeType: 'audio/wav'));
          await Future<void>.delayed(Duration(milliseconds: beep.duration + _PAUSE_MS));
        }
      }
    } catch (_) {
    } finally {
      _running = false;
    }
  }

  static Uint8List _sineWav(int frequency, int durationMs, {int sampleRate = 22050}) {
    final samples = sampleRate * durationMs ~/ 1000;
    final data = ByteData(44 + samples * 2);

    void tag(int offset, String s) {
      for (var i = 0; i < 4; i++) {
        data.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    tag(0, 'RIFF');
    data.setUint32(4, 36 + samples * 2, Endian.little);
    tag(8, 'WAVE');
    tag(12, 'fmt ');
    data.setUint32(16, 16, Endian.little); // length fmt-Chunk
    data.setUint16(20, 1, Endian.little); // PCM
    data.setUint16(22, 1, Endian.little); // mono
    data.setUint32(24, sampleRate, Endian.little);
    data.setUint32(28, sampleRate * 2, Endian.little); // Byterate
    data.setUint16(32, 2, Endian.little); // Blocksize
    data.setUint16(34, 16, Endian.little); // Bits pro Sample
    tag(36, 'data');
    data.setUint32(40, samples * 2, Endian.little);

    final fade = max(1, min(samples ~/ 10, sampleRate ~/ 100));
    for (var i = 0; i < samples; i++) {
      var envelope = 1.0;
      if (i < fade) {
        envelope = i / fade;
      } else if (i > samples - fade) {
        envelope = (samples - i) / fade;
      }
      var value = sin(2 * pi * frequency * i / sampleRate) * envelope * 0.5 * 32767;
      data.setInt16(44 + i * 2, value.round(), Endian.little);
    }
    return data.buffer.asUint8List();
  }
}
