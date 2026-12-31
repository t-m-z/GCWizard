/// Ergebnis- und Fehlerdarstellung einer Tool-Seite (SRP).
///
/// Warum separat? Die Tool-Seite soll nur zusammensetzen; wie ein Ergebnis
/// aussieht, gehört in ein eigenes Widget. So bleibt die Seite kleiner und die
/// Darstellung ist an einer Stelle testbar.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import 'result_opener.dart';
import 'tokens.dart';

import 'l10n.dart';
import 'services.dart' show FileSaver;
import 'sounds.dart';
import 'ui_kit/gcw_coordinate_format_choice.dart';
import 'ui_kit/gcw_painter.dart';
import 'ui_kit/gcw_result.dart';
import 'ui_kit/gcw_sound_player.dart';
import 'ui_kit/gcw_table.dart';

/// Kurze Textform einer Tool-Ausgabe für Verlaufszeile und Vorschau
/// (`display`; bei Abschnitten der erste). Kopiert wird `copy`, nicht dies.
String formatToolOutput(ToolOutput output) => switch (output) {
  SectionsOutput(:final sections) =>
    sections.isEmpty ? '' : formatToolOutput(sections.first.output),
  _ => output.display, // Anzeigewert des Kerns (OUT-009), nie `copy`
};

/// Zahl für die Anzeige: höchstens 12 gültige Stellen, ohne Nullen am Ende.
///
/// Warum hier und nicht im Kern? `100 °C → °F` ergibt in `double`
/// `212.00000000000003`. Der Kern liefert den exakten Rechenwert (der Server
/// gibt ihn so als JSON aus); wie viele Stellen man **sieht**, entscheidet die
/// UI (Q1-Prinzip „UI entscheidet über Darstellung“).
String formatNumber(num value) => displayNumber(value);

class GcwResultView extends StatefulWidget {
  const GcwResultView({
    super.key,
    required this.locale,
    this.output,
    this.error,
    required this.clipboard,
    required this.saveFile,
    this.coordinateFormat,
    this.ellipsoid = Ellipsoid.wgs84,
    this.onOpenMap,
    this.opener,
  });

  final String locale;
  final ToolOutput? output;
  final AppException? error;

  /// Für den Kopierknopf von `GcwResult` (App-Zwischenablage, STATE-039).
  final ClipboardService clipboard;

  /// Für den Speichern-Knopf von Dateien und Bildern (OUT-011).
  final FileSaver saveFile;

  /// Format für Koordinaten, bis der Nutzer hier ein anderes wählt (UI-219).
  final CoordinateFormatInfo? coordinateFormat;

  /// Womit gerechnet wurde; Formate wie UTM brauchen es zum Schreiben.
  final Ellipsoid ellipsoid;

  /// Ohne ihn bleibt „In Karte öffnen“ deaktiviert.
  final ValueChanged<MapScene>? onOpenMap;

  /// Öffnet Dateien, Bilder und Farben in anderen Tools; ohne ihn fehlen die
  /// Knöpfe.
  final ResultOpener? opener;

  @override
  State<GcwResultView> createState() => _GcwResultViewState();
}

class _GcwResultViewState extends State<GcwResultView> {
  /// Am Ergebnis gewähltes Ausgabeformat; es bleibt für weitere Läufe.
  CoordinateFormatInfo? _format;
  String? _subtype;

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale;
    if (widget.error != null) {
      final message = errorMessage(locale, widget.error!);
      return Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline),
              const SizedBox(width: GcwMetrics.space8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.output == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(GcwMetrics.space16),
          child: Text(tr(locale, 'result_empty')),
        ),
      );
    }

    // Ausgabe des Kerns → Abschnitte von `GcwResult` (Daten → Darstellung).
    final sections = _sections(widget.output!).toList();
    return GcwResult.sections(
      sections: sections,
      // Mehrere Abschnitte tragen eigene Labels; ein Kartentitel „Ergebnis“
      // darüber wäre doppelt. Ein einzelner Abschnitt zeigt seinen Titel.
      title: sections.length > 1 ? '' : sections.first.label,
      locale: locale,
      clipboard: widget.clipboard,
      saveFile: widget.saveFile,
      monospace: true, // Ergebnisse in Festbreite (THM-40)
    );
  }

  List<({String id, String title, void Function(FileValue file) open})>
  _openFile(String name, String? mime) => [
    if (widget.opener case final opener?)
      for (final target in opener.targets(name, mime))
        (
          id: target.id,
          title: tr(widget.locale, target.titleKey),
          open: (file) => opener.open(target, file),
        ),
  ];

  /// Ein Abschnitt je Ausgabe; Tabellen behalten ihre Zeilen, die Spaltenköpfe
  /// werden hier übersetzt (der Kern liefert Textschlüssel).
  Iterable<GcwResultSection> _sections(ToolOutput output, [String? label]) {
    final locale = widget.locale;
    return switch (output) {
      SectionsOutput(:final sections) => [
        for (final s in sections)
          ..._sections(s.output, tr(locale, s.labelKey)),
      ],
      TableOutput(
        :final columnKeys,
        :final colorColumns,
        :final images,
        :final links,
      ) =>
        [
          GcwResultSection(
            label: label ?? tr(locale, 'result'),
            columns: [for (final key in columnKeys) tr(locale, key)],
            rows: _translatedRows(output),
            colorColumns: colorColumns,
            images: images,
            link: links == null ? null : _link(output, links),
            openColor: switch (widget.opener) {
              ResultOpener(:final colorTarget?, :final openColor)
                  when colorColumns.isNotEmpty =>
                (
                  tooltip: tr(
                    locale,
                    'open_tool_with',
                  ).replaceAll('{tool}', tr(locale, colorTarget.titleKey)),
                  open: openColor,
                ),
              _ => null,
            },
          ),
        ],
      // Bytes: Bild (`image/*`) oder nur Beschreibung; nie ein Kopierknopf
      // (`copy == null`, OUT-006, A-33).
      BinaryOutput(:final bytes) => [
        GcwResultSection(
          label: label ?? tr(locale, 'result'),
          text: output.display,
          image: output.isImage ? bytes : null,
          file: () async => output.toFile(),
          openFile: _openFile(output.name ?? '', output.mime),
          copyable: false,
          footer: isPlayable(output.toFile())
              ? GcwSoundPlayer(output.toFile())
              : null,
        ),
      ],
      SceneOutput(:final scenes, :final name, :final large) => [
        GcwResultSection(
          label: label ?? tr(locale, 'result'),
          text: output.display,
          scenes: scenes,
          largeScenes: large,
          copyable: false,
          openFile: _openFile('$name.png', 'image/png'),
          file: () async => FileValue(
            '$name.png',
            await scenesToPng(scenes, large: large),
            mime: 'image/png',
          ),
        ),
      ],
      CoordinateOutput(:final coordinate) => [
        _coordinateSection([coordinate], label ?? tr(locale, 'result')),
      ],
      CoordinateListOutput(:final coordinates, :final details) => [
        _coordinateSection(
          coordinates,
          label ?? tr(locale, 'result'),
          numbered: true,
          details: details,
        ),
      ],
      MapOutput(:final scene) => [
        GcwResultSection(
          label: label ?? tr(locale, 'result.map'),
          text: '',
          copyable: false,
          footer: OutlinedButton.icon(
            key: const ValueKey('result.map'),
            onPressed: switch (widget.onOpenMap) {
              final open? => () => open(scene),
              null => null,
            },
            icon: const Icon(Icons.map_outlined),
            label: Text(tr(locale, 'map.open')),
          ),
        ),
      ],
      // Anzeige = `display`, Kopierknopf = exakter `copy` (OUT-003).
      // `CustomOutput`: eigene Ausgabe-View kommt mit Schritt 5 (ADR-0047);
      // bis dahin der Text.
      TextOutput() || NumberOutput() || CustomOutput() => [
        GcwResultSection(
          label: label ?? tr(locale, 'result'),
          text: output.display,
          copy: output.copy,
          copyable: output.copy != null,
          marks: output is TextOutput ? output.marks : const [],
          footer: switch (output) {
            TextOutput(:final noticeKey?) => _Notice(tr(locale, noticeKey)),
            _ => null,
          },
        ),
      ],
    };
  }

  GcwTableLink? _link(TableOutput table, TableLinks links) {
    final opener = widget.opener;
    final target = opener?.linkTarget(links);
    if (opener == null || target == null) return null;
    // Die Tabelle zeigt übersetzte Namen, darum zurück zum Wert.
    final translated = table.translatedColumns.contains(links.column);
    final values = {
      for (final MapEntry(:key, :value) in links.values.entries)
        translated ? tr(widget.locale, key) : key: value,
    };
    return (
      column: links.column,
      tooltip: tr(
        widget.locale,
        'open_tool_with',
      ).replaceAll('{tool}', tr(widget.locale, target.titleKey)),
      open: (cell) {
        if (values[cell] case final value?) opener.openLink(links, value);
      },
    );
  }

  /// Zellen mit Textschlüsseln übersetzt; wenn die Ausgabe es will, nach der
  /// ersten solchen Spalte sortiert.
  List<List<String>> _translatedRows(TableOutput table) {
    final translated = table.translatedColumns;
    if (translated.isEmpty) return table.rows;
    final rows = [
      for (final row in table.rows)
        [
          for (final (i, cell) in row.indexed)
            translated.contains(i) ? tr(widget.locale, cell) : cell,
        ],
    ];
    return table.sortTranslated
        ? sortRows(rows, translated.first, GcwSortDirection.ascending)
        : rows;
  }

  /// Koordinaten im gewählten Format, darunter die Formatwahl. Kopiert wird je
  /// Koordinate eine Zeile, wie in der alten App. [numbered]: als Tabelle.
  GcwResultSection _coordinateSection(
    List<Coordinate> coordinates,
    String label, {
    bool numbered = false,
    ({String labelKey, List<String> values})? details,
  }) {
    final locale = widget.locale;
    final format =
        _format ?? widget.coordinateFormat ?? catalogs.defaultFormat!;
    final options = format.options(
      _format == null ? null : _subtype,
      widget.ellipsoid,
    );
    final texts = [for (final c in coordinates) format.format(c, options)];
    return GcwResultSection(
      label: label,
      text: numbered ? null : texts.single,
      columns: numbered
          ? [tr(locale, 'result.number'), tr(locale, 'result.coordinate')]
          : null,
      rows: numbered
          ? [
              for (final (i, text) in texts.indexed)
                [
                  '${i + 1}',
                  // Eine dritte Spalte bräche auf dem Handy die Koordinate um.
                  if (details == null)
                    text
                  else
                    '$text\n${tr(locale, details.labelKey)}: '
                        '${details.values[i]}',
                ],
            ]
          : null,
      copy: texts.map((text) => text.replaceAll('\n', ' ')).join('\n'),
      footer: GcwCoordinateFormatChoice(
        locale: locale,
        label: tr(locale, 'coord.output_format'),
        format: format,
        subtype: options.subtype,
        keyPrefix: 'result',
        onChanged: (format, subtype) => setState(() {
          // Ohne Untertyp gilt der aus den Einstellungen, wenn er dazu passt.
          final preset = widget.coordinateFormat;
          _format = format.key == preset?.key ? preset : format;
          _subtype = subtype;
        }),
      ),
    );
  }
}

/// Hinweis zum Ergebnis, zum Beispiel ein zu kurzer Schlüssel.
class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.info_outline),
      const SizedBox(width: GcwMetrics.space8),
      Expanded(child: Text(text)),
    ],
  );
}
