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

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Beschreibung einer Spalte. Zielbild: Breite, Ausrichtung, sichtbar, Filter.
final class GcwTableColumn {
  const GcwTableColumn(this.label, {this.sortable = true});
  final String label;
  final bool sortable;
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
  int compare(List<String> a, List<String> b) => numeric
      ? num.parse(a[column].trim()).compareTo(num.parse(b[column].trim()))
      : a[column].toLowerCase().compareTo(b[column].toLowerCase());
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

class GcwTable extends StatefulWidget {
  const GcwTable({super.key, required this.columns, required this.rows});

  final List<GcwTableColumn> columns;
  final List<List<String>> rows;

  @override
  State<GcwTable> createState() => _GcwTableState();
}

class _GcwTableState extends State<GcwTable> {
  int? _column;
  GcwSortDirection? _direction;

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
      final icon = !active
          ? Icons.unfold_more
          : direction == GcwSortDirection.ascending
          ? Icons.arrow_upward
          : Icons.arrow_downward;
      final label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(c.label, style: theme.textTheme.labelLarge)),
          if (c.sortable) ...[
            const SizedBox(width: GcwMetrics.space4),
            Icon(
              icon,
              size: 16,
              color: active ? theme.colorScheme.primary : null,
            ),
          ],
        ],
      );
      return c.sortable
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

    return Table(
      key: const ValueKey('gcw_table'),
      columnWidths: const {0: IntrinsicColumnWidth()},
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
              for (final cell in row) _pad(SelectableText(cell, style: mono)),
            ],
          ),
      ],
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
