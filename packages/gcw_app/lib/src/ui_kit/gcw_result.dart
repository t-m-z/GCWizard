/// `GcwResult`: der eine Ergebnisblock jedes Tools (UI-Handbuch 42, UI-Spec 04 §4.1).
///
/// Karte mit Titel, markierbarem Inhalt und **Kopierknopf** (Schlüssel
/// `gcw_copy`) in der Kopfzeile. Kopieren schreibt in die Systemzwischenablage
/// **und** in die App-Zwischenablage (STATE-039); darum bauen Tools keine
/// eigenen Kopierknöpfe. Langer Text klappt nach `maxCollapsedLines` ein,
/// „Alles anzeigen“ öffnet ein Sheet.
///
/// `GcwResult.sections` zeigt mehrere Ausgaben in **einer** Karte, je
/// Abschnitt mit Label und eigenem Kopierknopf. Ein Abschnitt hat entweder
/// Text oder eine Tabelle; die Tabelle zeichnet keine eigene Karte.
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../file_problem.dart';
import '../l10n.dart';
import '../services.dart' show FileSaver;
import '../tokens.dart';
import 'gcw_painter.dart';
import 'gcw_table.dart';
import 'gcw_zoom.dart';

/// Ein Abschnitt: Label + Text **oder** Tabelle (Kopfzeile + Zeilen).
final class GcwResultSection {
  const GcwResultSection({
    required this.label,
    this.text,
    this.marks = const [],
    this.columns,
    this.rows,
    this.colorColumns = const {},
    this.images = const {},
    this.openColor,
    this.link,
    this.copy,
    this.image,
    this.copyable = true,
    this.file,
    this.openFile = const [],
    this.scenes,
    this.largeScenes = false,
    this.footer,
  }) : assert((text == null) != (rows == null), 'Text oder Tabelle');

  /// Bild-Abschnitt (`BinaryOutput` mit `image/*`, OUT-011): zeigt die Bytes
  /// per `Image.memory`; [text] ist dann die Beschreibung und das
  /// Semantics-Label.
  final Uint8List? image;

  /// `false` blendet den Kopierknopf aus (`copy == null`, OUT-006, A-33).
  final bool copyable;

  /// Zeichnungen (`SceneOutput`); [text] ist dann ihre Beschreibung.
  final List<PainterScene>? scenes;

  /// Zeichnungen in voller Breite statt nebeneinander (`SceneOutput.large`).
  final bool largeScenes;

  /// Datei hinter diesem Abschnitt; sie bekommt einen Speichern-Knopf. Erst
  /// der Knopf erzeugt sie.
  final Future<FileValue> Function()? file;

  /// Andere Tools für [file]: Titel und was die Wahl tut.
  final List<({String id, String title, void Function(FileValue file) open})>
  openFile;

  /// Bedienelement unter dem Inhalt, z. B. „In Karte öffnen“.
  final Widget? footer;

  final String label;
  final String? text;

  /// Hervorgehobene Stellen in [text] (`TextOutput.marks`).
  final List<TextMark> marks;
  final List<String>? columns;
  final List<List<String>>? rows;

  /// Spalten der Tabelle mit Farbwerten wie `#FF8000`.
  final Set<int> colorColumns;

  /// Antippbare Spalte der Tabelle (`GcwTable.link`).
  final GcwTableLink? link;

  /// Farbfelder der Tabelle antippen (`GcwTable.openColor`).
  final ({String tooltip, ValueChanged<String> open})? openColor;

  /// Bilder zur ersten Spalte der Tabelle: Text der Zelle → PNG.
  final Map<String, Uint8List> images;

  /// Exakter Kopierwert des Kerns (`ToolOutput.copy`, OUT-003). Fehlt er,
  /// gilt der angezeigte Text.
  final String? copy;

  /// Was der Kopierknopf kopiert: der Kopierwert, sonst Text bzw. Tabelle als
  /// Tab-getrennte Zeilen.
  String get copyText =>
      copy ?? text ?? [columns!, ...rows!].map((r) => r.join('\t')).join('\n');
}

class GcwResult extends StatelessWidget {
  /// Ein Ergebnistext. `title: null` zeigt „Ergebnis“, `''` keinen Titel.
  GcwResult({
    super.key,
    required String text,
    required this.locale,
    required this.clipboard,
    String? title,
    this.monospace = false,
    this.maxCollapsedLines = 12,
  }) : sections = [GcwResultSection(label: title ?? '', text: text)],
       saveFile = null,
       title = title;

  /// Mehrere Abschnitte in einer Karte, je mit eigenem Kopierknopf.
  const GcwResult.sections({
    super.key,
    required this.sections,
    required this.locale,
    required this.clipboard,
    this.saveFile,
    this.title,
    this.monospace = false,
    this.maxCollapsedLines = 12,
  });

  final List<GcwResultSection> sections;
  final String locale;
  final ClipboardService clipboard;

  /// Ohne ihn hat ein Abschnitt mit Datei keinen Speichern-Knopf.
  final FileSaver? saveFile;
  final String? title;
  final bool monospace;

  /// `0` = nie einklappen.
  final int maxCollapsedLines;

  @override
  Widget build(BuildContext context) {
    if (sections.every(
      (s) => (s.text ?? s.copyText).isEmpty && s.footer == null,
    )) {
      return const SizedBox.shrink(); // leeres Ergebnis: keine Karte
    }
    final single = sections.length == 1;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != '')
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title ?? tr(locale, 'result'),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  // Ein Abschnitt: Kopierknopf in der Kopfzeile (UI-Spec).
                  if (single) ..._buttons(context, sections.first),
                ],
              ),
            for (final section in sections) ...[
              const SizedBox(height: GcwMetrics.space8),
              if (!single)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        section.label,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                    ..._buttons(context, section),
                  ],
                ),
              if (section.image case final image?)
                _image(image, section.text ?? section.label, section.label)
              else if (section.scenes case final scenes?)
                GcwZoomable(
                  locale: locale,
                  title: section.label,
                  full: (_) => GcwPainterSheet(
                    scenes: scenes,
                    description: section.text ?? section.label,
                  ),
                  child: GcwPainterRow(
                    scenes: scenes,
                    large: section.largeScenes,
                    description: section.text ?? section.label,
                  ),
                )
              else if (section.text case final text?) ...[
                if (text.isNotEmpty) _text(context, text, section.marks),
              ] else
                GcwTable(
                  columns: [
                    for (final (i, c) in section.columns!.indexed)
                      GcwTableColumn(
                        c,
                        color: section.colorColumns.contains(i),
                      ),
                  ],
                  rows: section.rows!,
                  images: section.images,
                  openColor: section.openColor,
                  link: section.link,
                ),
              ?section.footer,
            ],
          ],
        ),
      ),
    );
  }

  /// Bild mit Beschreibung. Pixelgrafiken bleiben scharf (`none`); kann das
  /// Bild nicht dekodiert werden, steht die Beschreibung da (kein Absturz).
  Widget _image(Uint8List bytes, String description, String title) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 320),
        child: Image.memory(
          bytes,
          key: const ValueKey('result.image'),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          gaplessPlayback: true,
          semanticLabel: description,
          // Nur ein lesbares Bild lässt sich öffnen (sonst errorBuilder).
          frameBuilder: (_, child, _, _) => GcwZoomable(
            locale: locale,
            title: title,
            full: (_) => Image.memory(
              bytes,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
              semanticLabel: description,
            ),
            child: child,
          ),
          errorBuilder: (_, _, _) => Text(description),
        ),
      ),
      const SizedBox(height: GcwMetrics.space4),
      Text(description, key: const ValueKey('result')),
    ],
  );

  Widget _text(BuildContext context, String text, List<TextMark> marks) {
    final style = monospace
        ? Theme.of(context).textTheme.headlineSmall
        : Theme.of(context).textTheme.bodyLarge;
    final lines = '\n'.allMatches(text).length + 1;
    final collapsed = maxCollapsedLines > 0 && lines > maxCollapsedLines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _selectable(
          context,
          collapsed
              ? text.split('\n').take(maxCollapsedLines).join('\n')
              : text,
          marks,
          style,
          key: const ValueKey('result'),
        ),
        if (collapsed)
          TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(GcwMetrics.space16),
                  child: _selectable(context, text, marks, style),
                ),
              ),
            ),
            child: Text(tr(locale, 'show_all')),
          ),
      ],
    );
  }

  Widget _selectable(
    BuildContext context,
    String text,
    List<TextMark> marks,
    TextStyle? style, {
    Key? key,
  }) => marks.isEmpty
      ? SelectableText(text, key: key, style: style)
      : SelectableText.rich(
          _marked(context, text, marks),
          key: key,
          style: style,
        );

  /// Treffer fett auf farbigem Grund, abwechselnd in zwei Tönen. So bleiben
  /// zwei Treffer direkt nebeneinander unterscheidbar.
  TextSpan _marked(BuildContext context, String text, List<TextMark> marks) {
    final colors = Theme.of(context).colorScheme;
    final styles = [
      for (final (background, color) in [
        (colors.primaryContainer, colors.onPrimaryContainer),
        (colors.secondaryContainer, colors.onSecondaryContainer),
      ])
        TextStyle(
          backgroundColor: background,
          color: color,
          fontWeight: FontWeight.bold,
        ),
    ];
    final spans = <TextSpan>[];
    var at = 0;
    for (final (i, mark) in marks.indexed) {
      if (mark.start >= text.length) break; // eingeklappt
      final end = mark.end < text.length ? mark.end : text.length;
      spans
        ..add(TextSpan(text: text.substring(at, mark.start)))
        ..add(
          TextSpan(
            text: text.substring(mark.start, end),
            style: styles[i.isEven ? 0 : 1],
          ),
        );
      at = end;
    }
    return TextSpan(
      children: [
        ...spans,
        TextSpan(text: text.substring(at)),
      ],
    );
  }

  List<Widget> _buttons(BuildContext context, GcwResultSection section) => [
    if ((section.file, saveFile) case (final file?, final save?))
      IconButton(
        key: const ValueKey('gcw_save'),
        tooltip: tr(locale, 'file_save'),
        icon: const Icon(Icons.save_alt),
        onPressed: () => _save(context, file, save),
      ),
    if ((section.file, section.openFile) case (final file?, [_, ...]))
      PopupMenuButton<void Function(FileValue file)>(
        key: const ValueKey('gcw_open_file'),
        tooltip: tr(locale, 'file_open_in'),
        icon: const Icon(Icons.open_in_new),
        onSelected: (open) => _open(context, file, open),
        itemBuilder: (context) => [
          for (final target in section.openFile)
            PopupMenuItem(
              key: ValueKey('open_file.${target.id}'),
              value: target.open,
              child: Text(target.title),
            ),
        ],
      ),
    if (section.copyable) _copyButton(context, section),
  ];

  Future<void> _open(
    BuildContext context,
    Future<FileValue> Function() file,
    void Function(FileValue file) open,
  ) async {
    try {
      open(await file());
    } on Object catch (error, stack) {
      if (context.mounted) {
        reportFileProblem(
          context,
          tr(locale, 'file_open_failed'),
          error,
          stack,
        );
      }
    }
  }

  Future<void> _save(
    BuildContext context,
    Future<FileValue> Function() file,
    FileSaver save,
  ) async {
    try {
      final saved = await save(await file());
      if (!saved || !context.mounted) return;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(tr(locale, 'file_saved'))));
    } on Object catch (error, stack) {
      if (context.mounted) {
        reportFileProblem(
          context,
          tr(locale, 'file_save_failed'),
          error,
          stack,
        );
      }
    }
  }

  Widget _copyButton(BuildContext context, GcwResultSection section) =>
      IconButton(
        key: const ValueKey('gcw_copy'),
        tooltip: tr(locale, 'copy'),
        icon: const Icon(Icons.copy),
        onPressed: () =>
            copyResultText(context, locale, clipboard, section.copyText),
      );
}

/// Kopiert in die Systemzwischenablage **und** die App-Zwischenablage und
/// meldet es kurz. Auch für eigene Ausgabe-Views (ADR-0047), damit „Kopieren“
/// überall gleich wirkt (OUT-003).
Future<void> copyResultText(
  BuildContext context,
  String locale,
  ClipboardService clipboard,
  String text,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  await clipboard.add(text); // App-Zwischenablage
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(tr(locale, 'copied'))));
}
