/// Port „Datei auswählen“ (ADR-0052, UI-029, Q4).
///
/// Warum ein Port? Der Dateidialog ist Plattform (Android, iOS, Web
/// verschieden) und braucht in der Regel ein Paket wie `file_picker`. Das
/// Paket gehört **hinter** diese Schnittstelle (Wrapper-Pflicht, Q4): Tools,
/// Formular und Renderer kennen nur `FilePickerPort`.
///
/// Die App nutzt `PlatformFilePicker` (`platform/files.dart`). Tests setzen
/// einen eigenen Port ein, der Bytes direkt liefert
/// (`test/support/fake_file_picker.dart`), oder [UnwiredFilePicker].
library;

import 'package:gcw_core/gcw_core.dart';

abstract interface class FilePickerPort {
  /// `false`: Es gibt keine echte Auswahl; die UI sperrt den Knopf und zeigt
  /// den Hinweis, statt einen leeren Dialog zu versprechen.
  bool get isWired;

  /// Lässt den Nutzer eine Datei wählen. `null` = abgebrochen. Die Filter sind
  /// Wünsche an den Dialog; geprüft wird später im Kern (`FileFieldKind`).
  Future<FileValue?> pick({
    List<String> extensions = const [],
    List<String> mimeTypes = const [],
  });
}

/// Keine Auswahl: Die Oberfläche zeigt einen Hinweis und sperrt den Knopf.
final class UnwiredFilePicker implements FilePickerPort {
  const UnwiredFilePicker();

  @override
  bool get isWired => false;

  @override
  Future<FileValue?> pick({
    List<String> extensions = const [],
    List<String> mimeTypes = const [],
  }) async => null;
}
