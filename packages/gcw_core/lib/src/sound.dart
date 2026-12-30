/// Port „Ton entpacken“ (ARCH-005, TOOL-054).
///
/// Tools lesen Ton als WAV. MP3, OGG und Ähnliches kann nur das Gerät
/// entpacken. Der Host tut das **vor** dem Lauf und legt das Ergebnis als
/// `FileValue.wav` neben die unveränderte Datei; so bleibt der `RunContext`,
/// wie er ist (RUN-006). Ein Host ohne Decoder (Server) lässt den Schritt aus,
/// dann meldet das Tool, dass es die Datei nicht lesen kann.
library;

import 'dart:typed_data';

import '../domain/files/file_type.dart';
import 'fields.dart';
import 'files.dart';
import 'tool.dart';

/// Längere Töne entpackt der Host nicht: Zehn Minuten Stereo sind schon rund
/// 100 MB.
const maxSoundLength = Duration(minutes: 10);

/// Wandelt [bytes] in WAV um. [extension] ist die Art der Datei, zum Beispiel
/// `mp3`. `null` heißt: geht hier nicht oder ist länger als [maxSoundLength].
typedef SoundDecoder = Future<Uint8List?> Function(
  Uint8List bytes,
  String extension,
);

/// Schon entpackte Dateien. Ein `Expando` hält nichts fest: Verschwindet die
/// Datei mit ihrem Tab, verschwindet auch ihr Ton.
final _decoded = Expando<Future<FileValue>>();

/// [values], aber mit entpacktem Ton in den Feldern, die das erlauben
/// (`FileFieldKind.sound`).
Future<Map<String, Object?>> decodeSounds(
  ToolDefinition definition,
  Map<String, Object?> values,
  SoundDecoder decode,
) async {
  final result = {...values};
  for (final field in definition.body.fields) {
    final value = values[field.id];
    if (field.kind case FileFieldKind(sound: true, :final maxBytes)
        when value is FileValue &&
            value.wav == null &&
            (maxBytes == null || value.size <= maxBytes)) {
      result[field.id] = await (_decoded[value] ??= _decode(value, decode));
    }
  }
  return result;
}

Future<FileValue> _decode(FileValue file, SoundDecoder decode) async {
  final type = fileTypeOf(file.bytes).extension;
  if (type == 'wav') return file;
  final wav = await decode(
    file.bytes,
    // Rohes AAC hat keine eindeutige Kennung; dann hilft nur der Name.
    soundTypes.contains(type) ? type : file.extension,
  );
  return wav == null
      ? file
      : FileValue(file.name, file.bytes, mime: file.mime, wav: wav);
}

/// Tonarten nach `fileTypeOf`, die ein Gerät entpacken kann.
const soundTypes = {'mp3', 'ogg', 'flac', 'mp4'};

/// Art des Tons in [file], ohne Angabe des Absenders nach dem Inhalt.
String soundMimeOf(FileValue file) => file.mime ?? fileTypeOf(file.bytes).mime;
