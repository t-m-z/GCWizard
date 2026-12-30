/// WAV-Dateien lesen (RIFF, PCM und IEEE-Gleitkomma).
/// Aufbau: https://www.mmsp.ece.mcgill.ca/Documents/AudioFormats/WAVE/WAVE.html
library;

import 'dart:math';
import 'dart:typed_data';

import '../../../../domain/files/file_type.dart';
import '../../../../src/result.dart';
import '../../../../src/sound.dart';

/// Ein Ton in Rohform; [sample] rechnet die Werte erst bei Bedarf um.
final class Wav {
  final int sampleRate, channels, bits;
  final bool float;

  /// Zeitpunkte, je einer mit einem Wert für jeden Kanal.
  final int frames;
  final ByteData _data;

  const Wav._(
    this._data, {
    required this.sampleRate,
    required this.channels,
    required this.bits,
    required this.float,
    required this.frames,
  });

  double get seconds => frames / sampleRate;

  /// Ausschlag von -1 bis 1.
  double sample(int frame, int channel) {
    final bytes = bits ~/ 8, at = (frame * channels + channel) * bytes;
    if (float) {
      final value = bits == 32
          ? _data.getFloat32(at, Endian.little)
          : _data.getFloat64(at, Endian.little);
      return value.isNaN ? 0 : value.clamp(-1, 1).toDouble();
    }
    return switch (bits) {
      8 => (_data.getUint8(at) - 128) / 128,
      16 => _data.getInt16(at, Endian.little) / 32768,
      24 =>
        (_data.getInt8(at + 2) * 65536 + _data.getUint16(at, Endian.little)) /
            8388608,
      _ => _data.getInt32(at, Endian.little) / 2147483648,
    };
  }
}

const _damaged = Err<Wav>(
  AppException('error_waveform_damaged', fields: {'field': 'file'}),
);

/// Kennung für „Näheres im erweiterten Teil“ (WAVE_FORMAT_EXTENSIBLE).
const _extensible = 0xFFFE;

Result<Wav> readWav(Uint8List bytes) {
  final type = fileTypeOf(bytes).extension;
  if (type != 'wav') {
    return Err(
      AppException(
        const {...soundTypes, 'wmv', 'snd'}.contains(type)
            ? 'error_waveform_compressed'
            : 'error_waveform_type',
        fields: {'field': 'file', 'type': type},
      ),
    );
  }
  final data = ByteData.sublistView(bytes);
  (int format, int channels, int rate, int bits)? head;
  for (var at = 12; at + 8 <= bytes.length;) {
    final name = String.fromCharCodes(bytes, at, at + 4);
    final size = data.getUint32(at + 4, Endian.little);
    at += 8;
    if (name == 'fmt ') {
      if (size < 16 || at + size > bytes.length) return _damaged;
      int short(int offset) => data.getUint16(at + offset, Endian.little);
      final format = short(0);
      head = (
        format == _extensible && size >= 26 ? short(24) : format,
        short(2),
        data.getUint32(at + 4, Endian.little),
        short(14),
      );
    } else if (name == 'data') {
      if (head == null) return _damaged;
      final (format, channels, rate, bits) = head;
      if (channels == 0 || rate == 0) return _damaged;
      final known = switch (format) {
        1 => const {8, 16, 24, 32},
        3 => const {32, 64},
        _ => const <int>{},
      };
      if (!known.contains(bits)) {
        return Err(
          AppException(
            'error_waveform_coding',
            fields: {'field': 'file', 'format': format, 'bits': bits},
          ),
        );
      }
      // Bei Aufnahmen, die abbrachen, steht hier oft 0 oder zu viel.
      final rest = bytes.length - at;
      final length = size == 0 ? rest : min(size, rest);
      final frames = length ~/ (channels * bits ~/ 8);
      if (frames == 0) return _damaged;
      return Ok(
        Wav._(
          ByteData.sublistView(bytes, at),
          sampleRate: rate,
          channels: channels,
          bits: bits,
          float: format == 3,
          frames: frames,
        ),
      );
    }
    at += size + (size & 1);
  }
  return _damaged;
}
