/// Dateien wählen und speichern. Einzige Datei, die `file_picker` kennt
/// (Wrapper-Pflicht, Q4, UI-029); alle anderen nutzen `AppServices.filePicker`
/// und `AppServices.saveFile`.
library;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:gcw_core/gcw_core.dart';

import '../src/file_picker_port.dart';

/// Dateidialog der Plattform.
final class PlatformFilePicker implements FilePickerPort {
  const PlatformFilePicker();

  @override
  bool get isWired => true;

  @override
  Future<FileValue?> pick({
    List<String> extensions = const [],
    List<String> mimeTypes = const [],
  }) async {
    // Der Dialog kann nur nach Endung oder nach „Bild“ filtern. Bei anderen
    // MIME-Typen zeigt er alles; der Kern prüft die Datei danach ohnehin.
    final type = switch ((extensions.isEmpty, mimeTypes)) {
      (false, []) => FileType.custom,
      (true, ['image/*']) => FileType.image,
      _ => FileType.any,
    };
    final file = await FilePicker.pickFile(
      type: type,
      allowedExtensions: type == FileType.custom ? extensions : null,
    );
    if (file == null) return null;
    return FileValue(
      file.name,
      await file.readAsBytes(),
      mime: file.xFile.mimeType,
    );
  }
}

/// Fragt nach dem Ort und schreibt [file]; im Web startet der Download.
/// `false`: abgebrochen. Kann die Datei nicht geschrieben werden, wirft der
/// Aufruf.
Future<bool> saveFile(FileValue file) async {
  final uri = await FilePicker.saveFile(
    fileName: fileNameWithExtension(file),
    bytes: file.bytes,
    mimeType: file.mime ?? 'application/octet-stream',
  );
  // Im Web kommt immer `null`: Ob der Nutzer den Download behält, erfährt die
  // App nicht (WEB-53).
  return kIsWeb || uri != null;
}

/// Name mit Endung; ohne eine lehnt der Browser-Weg des Pakets ab.
@visibleForTesting
String fileNameWithExtension(FileValue file) {
  if (file.extension.isNotEmpty) return file.name;
  final image = RegExp(r'^image/([a-z0-9]+)$').firstMatch(file.mime ?? '');
  return '${file.name}.${image?.group(1) ?? 'bin'}';
}
