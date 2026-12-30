/// `GcwTable`: Tabellenausgabe des UI-Kits (UI-Handbuch 42, Zielbild: sehr
/// konfigurierbar). Der Prototyp zeigt **exemplarisch das Sortieren**:
///
/// - Tippen auf einen Spaltenkopf sortiert aufsteigend, erneutes Tippen
///   absteigend, ein drittes Mal stellt die Originalreihenfolge wieder her.
/// - Spalten, deren Zellen alle Zahlen sind, sortieren **numerisch**
///   (`2` vor `10`), alle anderen alphabetisch ohne Groß/Klein.
/// - Der Sortierzustand ist Darstellung, kein Ergebnis: Er lebt im `State`
///   dieses Widgets und ändert nichts an den Daten des Kerns (`TableOutput`).
///
/// Weitere Optionen des Zielbilds (Spalten ein-/ausblenden, Filter, feste
/// Kopfzeile, Export) hängen später an derselben Stelle an: `GcwTableColumn`.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart' show normalizeSearch;
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Beschreibung einer Spalte. Zielbild: Breite, Ausrichtung, sichtbar, Filter.
final class GcwTableColumn {
  const GcwTableColumn(this.label, {this.sortable = true, this.color = false});
  final String label;
  final bool sortable;

  /// Die Zellen sind Farbwerte wie `#FF8000`; daneben steht die Farbe.
  final bool color;
}

/// Sortierrichtung; `null` = Originalreihenfolge.
enum GcwSortDirection { ascending, descending }

/// Sortiert [rows] nach Spalte [column] – als reine Funktion ohne Widget testbar.
List<List<String>> sortRows(
  List<List<String>> rows,
  int column,
  GcwSortDirection direction,
) {
  final numeric = rows.every((r) => num.tryParse(r[column].trim()) != null);
  // Umlaute und Akzente ordnen sich beim Grundbuchstaben ein: „Ägypten“ steht
  // unter A, nicht hinter Z.
  final keys = numeric
      ? const <String, String>{}
      : {
          for (final row in rows)
            row[column]: '${normalizeSearch(row[column])} ${row[column]}'
                .toLowerCase(),
        };
  int compare(List<String> a, List<String> b) => numeric
      ? num.parse(a[column].trim()).compareTo(num.parse(b[column].trim()))
      : keys[a[column]]!.compareTo(keys[b[column]]!);
  // `List.sort` ist in Dart nicht stabil. Bei Gleichstand entscheidet darum
  // die Originalposition, damit gleiche Werte ihre Reihenfolge behalten.
  final sign = direction == GcwSortDirection.ascending ? 1 : -1;
  final indexed = [...rows.indexed]
    ..sort((a, b) {
      final byValue = compare(a.$2, b.$2) * sign;
      return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
    });
  return [for (final (_, row) in indexed) row];
}

/// Macht die Zellen einer Spalte antippbar; `open` bekommt den Text der Zelle.
typedef GcwTableLink = ({
  int column,
  String tooltip,
  ValueChanged<String> open,
});

class GcwTable extends StatefulWidget {
  const GcwTable({
    super.key,
    required this.columns,
    required this.rows,
    this.images = const {},
    this.openColor,
    this.link,
  });

  final GcwTableLink? link;

  /// Ab so vielen Zeilen rollt die Tabelle in einem eigenen Fenster und baut
  /// nur die sichtbaren Zeilen (ADR-0014). Es fehlt keine Zeile.
  static const int virtualFrom = 100;

  /// Höhe dieses Fensters.
  static const double windowHeight = 480;

  final List<GcwTableColumn> columns;
  final List<List<String>> rows;

  /// Bilder zur ersten Spalte: Text der Zelle → PNG, dunkel auf hell.
  final Map<String, Uint8List> images;

  /// Macht die Farbfelder antippbar: Tooltip und was mit dem Farbwert geschieht.
  final ({String tooltip, ValueChanged<String> open})? openColor;

  /// Kantenlänge dieser Bilder.
  static const double imageSize = 56;

  @override
  State<GcwTable> createState() => _GcwTableState();
}

class _GcwTableState extends State<GcwTable> {
  int? _column;
  GcwSortDirection? _direction;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// aufsteigend → absteigend → unsortiert → aufsteigend …
  void _tap(int column) => setState(() {
    if (_column != column) {
      _column = column;
      _direction = GcwSortDirection.ascending;
    } else {
      _direction = switch (_direction) {
        GcwSortDirection.ascending => GcwSortDirection.descending,
        GcwSortDirection.descending || null => null,
      };
      if (_direction == null) _column = null;
    }
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mono = monoStyle(context);
    final column = _column;
    final direction = _direction;
    final rows = column == null || direction == null
        ? widget.rows
        : sortRows(widget.rows, column, direction);

    Widget head(int i, GcwTableColumn c) {
      final active = i == column;
      // Bei einer einzelnen Zeile gibt es nichts zu sortieren.
      final sortable = c.sortable && rows.length > 1;
      final icon = !active
          ? Icons.unfold_more
          : direction == GcwSortDirection.ascending
          ? Icons.arrow_upward
          : Icons.arrow_downward;
      final label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(c.label, style: theme.textTheme.labelLarge)),
          if (sortable) ...[
            const SizedBox(width: GcwMetrics.space4),
            Icon(
              icon,
              size: 16,
              color: active ? theme.colorScheme.primary : null,
            ),
          ],
        ],
      );
      return sortable
          ? InkWell(
              key: ValueKey('gcw_table.sort.$i'),
              onTap: () => _tap(i),
              // Tippziel ≥ 48 dp (THM-27), auch wenn die Zeile schmaler wirkt.
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: GcwMetrics.minTap),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _pad(label),
                ),
              ),
            )
          : _pad(label);
    }

    if (rows.length >= GcwTable.virtualFrom) {
      return _window(context, rows, head, mono);
    }
    return Table(
      key: const ValueKey('gcw_table'),
      // So breit wie der längste Text, höchstens die halbe Tabelle. Sonst
      // bleibt auf dem Handy kein Platz für die Werte. Eine einzige Spalte
      // bekommt die ganze Breite.
      columnWidths: widget.columns.length == 1
          ? null
          : const {
              0: MinColumnWidth(
                IntrinsicColumnWidth(),
                FractionColumnWidth(0.5),
              ),
            },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      children: [
        TableRow(
          children: [for (final (i, c) in widget.columns.indexed) head(i, c)],
        ),
        for (final (i, row) in rows.indexed)
          TableRow(
            // ungerade Zeilen hinterlegt (ui:R21 `surfaceContainerLow`)
            decoration: i.isOdd
                ? BoxDecoration(color: theme.colorScheme.surfaceContainerLow)
                : null,
            children: [
              for (final (i, cell) in row.indexed) _cell(i, cell, mono),
            ],
          ),
      ],
    );
  }

  /// Kopfzeile, darunter ein rollendes Fenster mit den Zeilen.
  Widget _window(
    BuildContext context,
    List<List<String>> rows,
    Widget Function(int, GcwTableColumn) head,
    TextStyle? mono,
  ) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // So breit wie der längste Text, höchstens die halbe Tabelle. Die
        // Schrift ist gleich breit, darum genügt der längste Eintrag.
        final longest = rows.fold(
          '',
          (best, row) => row.first.length > best.length ? row.first : best,
        );
        final first = math.min(
          math.max(
            math.max(
              _textWidth(context, longest, mono),
              widget.images.isEmpty ? 0 : GcwTable.imageSize,
            ),
            // Kopf mit Sortierzeichen
            _textWidth(
                  context,
                  widget.columns.first.label,
                  theme.textTheme.labelLarge,
                ) +
                GcwMetrics.space24,
          ),
          constraints.maxWidth / 2,
        );
        Widget line(Widget Function(int column) cell) => Row(
          children: [
            SizedBox(width: first + 2 * GcwMetrics.space8, child: cell(0)),
            for (var i = 1; i < widget.columns.length; i++)
              Expanded(child: cell(i)),
          ],
        );
        return Column(
          key: const ValueKey('gcw_table'),
          children: [
            line((i) => head(i, widget.columns[i])),
            SizedBox(
              height: GcwTable.windowHeight,
              child: Scrollbar(
                controller: _scroll,
                thumbVisibility: true,
                child: ListView.builder(
                  controller: _scroll,
                  itemCount: rows.length,
                  itemBuilder: (context, index) => ColoredBox(
                    color: index.isOdd
                        ? theme.colorScheme.surfaceContainerLow
                        : Colors.transparent,
                    child: line((i) => _cell(i, rows[index][i], mono)),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static double _textWidth(
    BuildContext context,
    String text,
    TextStyle? style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  Widget _cell(int column, String cell, TextStyle? style) {
    if (widget.link case final link? when link.column == column) {
      return _linkCell(link, cell, style);
    }
    final text = SelectableText(cell, style: style);
    if (column == 0) {
      if (widget.images[cell] case final image?) {
        return _pad(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: GcwTable.imageSize,
                height: GcwTable.imageSize,
                color: Colors.white,
                child: Image.memory(
                  image,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
              text,
            ],
          ),
        );
      }
    }
    final color = widget.columns[column].color
        ? int.tryParse(cell.replaceFirst('#', ''), radix: 16)
        : null;
    if (color == null) return _pad(text);
    final swatch = Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Color(0xFF000000 | color),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
    );
    return _pad(
      Wrap(
        spacing: GcwMetrics.space8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (widget.openColor case final target?)
            IconButton(
              key: ValueKey('gcw_table.color.$cell'),
              tooltip: target.tooltip,
              onPressed: () => target.open(cell),
              icon: swatch,
            )
          else
            swatch,
          text,
        ],
      ),
    );
  }

  Widget _linkCell(GcwTableLink link, String cell, TextStyle? style) {
    return Tooltip(
      message: link.tooltip,
      // Der Name allein sagt beim Vorlesen genug.
      excludeFromSemantics: true,
      child: Semantics(
        link: true,
        child: InkWell(
          key: ValueKey('gcw_table.link.$cell'),
          onTap: () => link.open(cell),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: GcwMetrics.minTap),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _pad(
                Text(
                  cell,
                  // Schrift wie sonst: Die Akzentfarbe wäre auf Hell kaum
                  // zu lesen.
                  style: (style ?? const TextStyle()).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: Theme.of(context).colorScheme.primary,
                    decorationThickness: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: GcwMetrics.space8,
      vertical: GcwMetrics.space4,
    ),
    child: child,
  );
}
