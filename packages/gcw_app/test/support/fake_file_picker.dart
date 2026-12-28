// Test-Port für die Dateiauswahl (ADR-0052, UI-029): liefert vorgegebene
// Bytes, ohne Dialog und ohne Plattform. So prüft jedes Tool mit `FileField`
// seine Oberfläche, ohne ein Paket wie `file_picker` zu brauchen.
import 'package:gcw_app/src/file_picker_port.dart';
import 'package:gcw_core/gcw_core.dart';

final class FakeFilePicker implements FilePickerPort {
  FakeFilePicker(this.next);

  /// Wird beim nächsten `pick()` geliefert; `null` = Nutzer bricht ab.
  FileValue? next;

  /// Filter des letzten Aufrufs (zur Prüfung, dass das Feld sie weitergibt).
  List<String> lastExtensions = const [];
  int calls = 0;

  @override
  bool get isWired => true;

  @override
  Future<FileValue?> pick({
    List<String> extensions = const [],
    List<String> mimeTypes = const [],
  }) async {
    calls++;
    lastExtensions = extensions;
    return next;
  }
}
