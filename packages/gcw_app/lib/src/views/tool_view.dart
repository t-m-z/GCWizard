/// Schnittstelle für eigene Tool-Views (`CustomBody`, ADR-0047, BODY-xxx).
///
/// Die **Definition bleibt Daten** im Kern: Sie sagt nur „eigene Eingabe“,
/// „eigene Ausgabe“ oder „beides“ (`CustomKind`) und nennt die Standard-Felder.
/// Die View steht in der App, im Ordner `gcw_app/lib/tools/<kategorie>/<id>/view.dart`,
/// und wird über die Tool-ID aus der generierten, deferred `custom_views.g.dart`
/// geladen (ADR-0051). Warum so? Der Server und der Kern kennen keine Widgets.
///
/// Was Standard bleibt, auch mit eigener View: Felder (= Tab-Zustand), Lauf,
/// `ToolOutput` mit `copy`/`display`, Tab-Vorschau, Verlauf, Link, Fehler.
/// Die View hält **keinen eigenen Zustand**: Was wiederherstellbar sein soll,
/// steht in den Feldwerten (`ToolViewController.setValue`).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../result_opener.dart';
import '../../platform/map/map_surface.dart';
import '../fields/field_renderer.dart';
import '../file_picker_port.dart';
import '../location_port.dart';
import '../services.dart' show FileSaver, UrlOpener;
import '../tool_data.dart';
import '../tool_form.dart';
import 'symbol_table_library.dart';

/// Was eine View vom Rahmen braucht, bewusst schmal (ISP).
final class ToolViewController {
  const ToolViewController({
    required this.definition,
    required this.form,
    required this.locale,
    required this.clipboard,
    required this.state,
    required this.symbolTables,
    required this.data,
    required this.map,
    this.coordinateFormat,
    this.ellipsoid = Ellipsoid.wgs84,
    required this.lengthUnit,
    this.location = const UnwiredLocation(),
    this.filePicker = const UnwiredFilePicker(),
    this.saveFile,
    this.onStart,
    this.onCancel,
    this.onOpenTool,
    this.opener,
  });

  final ToolDefinition definition;
  final ToolForm form;
  final String locale;
  final ClipboardService clipboard;

  /// Karte und Öffner für ihre Quellenangabe, für `GcwMapFrame`.
  final ({MapSurface surface, UrlOpener openUrl}) map;

  /// Standardformat aus den Einstellungen, samt Untertyp.
  final CoordinateFormatInfo? coordinateFormat;

  /// Ellipsoid aus den Einstellungen, für Views ohne `ellipsoidField`.
  final Ellipsoid ellipsoid;

  /// Längeneinheit aus den Einstellungen, sonst Meter.
  final UnitInfo lengthUnit;

  /// Eigener Standort des Geräts.
  final LocationPort location;

  /// Speichert eine Datei aus dem Ergebnis.
  final FileSaver? saveFile;

  /// Dateiauswahl für Dateifelder in [field].
  final FilePickerPort filePicker;

  /// Alle Symboltabellen, für Views, die mehrere davon zeigen.
  final SymbolTableLibrary symbolTables;

  /// Eigene Sammlung des Tools, unabhängig von Tab und Verlauf.
  final ToolDataStore data;

  /// Lauf-Zustand, nur lesen.
  final RunState state;
  final VoidCallback? onStart;
  final VoidCallback? onCancel;
  final Future<void> Function(OpenToolAction action)? onOpenTool;

  /// Für `GcwResultView`: Dateien des Ergebnisses in anderen Tools öffnen.
  final ResultOpener? opener;

  /// Aktuelle Rohwerte (wie im Tab-Snapshot).
  Map<String, Object?> get values => form.values();

  ToolOutput? get output => state.output;

  /// Setzt einen Feldwert; die Seite rechnet und speichert wie bei Tastendruck.
  void setValue(String id, Object? value) {
    final field = definition.body.fields.firstWhere((f) => f.id == id);
    switch (field.kind) {
      case TextFieldKind() ||
          DisplayFieldKind() ||
          BoardFieldKind() ||
          IntegerFieldKind() ||
          SeedFieldKind() ||
          DecimalFieldKind() ||
          CoordinateFieldKind():
        form.textController(id).text = value?.toString() ?? '';
      case DateTimeFieldKind():
        form.setDateTime(id, value?.toString() ?? '');
      default:
        form.pick(field, value);
    }
  }

  /// Das **Standard-Widget** eines Feldes (mit Fehlermarkierung). Eigene Views
  /// ordnen Standardfelder neu an, statt sie nachzubauen.
  Widget field(String id) {
    final spec = definition.body.fields.firstWhere((f) => f.id == id);
    final error = state.error;
    return buildField(
      FieldRenderContext(
        field: spec,
        form: form,
        locale: locale,
        clipboard: clipboard,
        location: location,
        filePicker: filePicker,
        error: error?.fields['field'] == id ? error : null,
      ),
    );
  }

  Future<void> openTool(OpenToolAction action) async =>
      onOpenTool?.call(action);
}

/// Eine eigene View. Alle Methoden sind optional: `null` heißt „Standard“.
abstract class ToolViewBuilder {
  const ToolViewBuilder();

  /// Eigene Eingabe (`input`/`full`).
  Widget? build(BuildContext context, ToolViewController c) => null;

  /// Eigene Ausgabe (`output`/`full`) für ein fertiges Ergebnis.
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) => null;

  /// Eigene Tab-Vorschau, nur Text (ADR-0049, NAV-031 a). `title` ist der
  /// übersetzte Tool-Titel. `null` = Standardvorschau.
  TabPreview? previewOf(Map<String, Object?> values, {required String title}) =>
      null;
}
