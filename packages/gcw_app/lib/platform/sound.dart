/// Ton entpacken. Einzige Datei, die `audio_decoder` kennt (Wrapper-Pflicht,
/// Q4); alle anderen nutzen `AppServices.decodeSound`.
library;

import 'package:audio_decoder/audio_decoder.dart';
import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

/// [bytes] als WAV mit 16 Bit; `null`: Das Gerät kennt die Art nicht, die Datei
/// ist beschädigt oder der Ton zu lang.
Future<Uint8List?> decodeSound(Uint8List bytes, String extension) async {
  // Der Name ist frei wählbar und wird auf Android Teil eines Dateinamens.
  final hint = RegExp(r'^[a-z0-9]{1,5}$').hasMatch(extension)
      ? extension
      : 'mp3';
  try {
    // Der Browser müsste für die Länge schon alles entpacken.
    if (!kIsWeb) {
      final info = await AudioDecoder.getAudioInfoBytes(
        bytes,
        formatHint: hint,
      );
      if (info.duration > maxSoundLength) return null;
    }
    final wav = await AudioDecoder.convertToWavBytes(
      bytes,
      formatHint: hint,
      bitDepth: 16,
    );
    // Das Paket schreibt den Kopf immer gleich: Byte je Sekunde ab Stelle 28.
    final rate = ByteData.sublistView(wav).getUint32(28, Endian.little);
    return wav.length > rate * maxSoundLength.inSeconds + 44 ? null : wav;
  } on Object {
    // Welche Fehler kommen, hängt vom Gerät ab. Das Tool sagt es dem Nutzer.
    return null;
  }
}
