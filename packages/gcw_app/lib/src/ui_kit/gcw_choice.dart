/// `GcwChoice`: Auswahl aus 2 bis n Optionen (UI-Handbuch 41, UI-Spec 04 §3.6).
///
/// Die Darstellung bestimmt die **`auto`-Regel**, nicht der Aufrufer:
///
/// | Fall | Darstellung |
/// |---|---|
/// | 2 ≤ n ≤ 4 und alle Beschriftungen passen | Segmente |
/// | n ≤ 4, aber eine passt nicht, oder 5 ≤ n ≤ 12 | Auswahlfeld |
/// | n > 12 oder `searchable` | Auswahlfeld mit Suche |
///
/// „Passt“ misst ein `TextPainter` mit dem **aktuellen Textskalierer**:
/// `Breite + 24 ≤ (verfügbar − 6) / n`. Darum wechselt dieselbe Auswahl bei
/// langer Übersetzung oder großer Schrift von selbst zum Auswahlfeld.
library;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

enum GcwChoiceStyle { auto, segmented, picker }

/// Die `auto`-Regel als reine Funktion (ohne Widget testbar).
GcwChoiceStyle resolveChoiceStyle({
  required List<String> labels,
  required double maxWidth,
  required TextStyle style,
  required TextScaler scaler,
  bool searchable = false,
}) {
  final n = labels.length;
  if (searchable || n < 2 || n > 4) return GcwChoiceStyle.picker;
  final slot = (maxWidth - 6) / n;
  for (final label in labels) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final fits = painter.width + 24 <= slot;
    painter.dispose();
    if (!fits) return GcwChoiceStyle.picker;
  }
  return GcwChoiceStyle.segmented;
}

class GcwChoice<T extends Object> extends StatelessWidget {
  const GcwChoice({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.style = GcwChoiceStyle.auto,
    this.searchable = false,
    this.errorText,
    this.showLabel = true,
  });

  final String label;

  /// Wert und übersetzte Beschriftung je Option, in Anzeigereihenfolge.
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// Nur mit Begründung von `auto` abweichen (`// GCW-STYLE: <Grund>`).
  final GcwChoiceStyle style;
  final bool searchable;
  final String? errorText;

  /// `false` lässt [label] über den Segmenten weg, wenn sie für sich sprechen.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    assert(options.isNotEmpty, 'GcwChoice braucht Optionen');
    // `LayoutBuilder`: Die Regel braucht die echte verfügbare Breite.
    return LayoutBuilder(
      builder: (context, constraints) {
        final resolved = style != GcwChoiceStyle.auto
            ? style
            : resolveChoiceStyle(
                labels: [for (final (_, text) in options) text],
                maxWidth: constraints.maxWidth,
                style: Theme.of(context).textTheme.labelLarge!,
                scaler: MediaQuery.textScalerOf(context),
                searchable: searchable,
              );
        return resolved == GcwChoiceStyle.segmented
            ? _segments(context)
            : _picker();
      },
    );
  }

  Widget _segments(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (showLabel) ...[
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: GcwMetrics.space4),
      ],
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<T>(
          key: const ValueKey('gcw_choice.segmented'),
          showSelectedIcon: false, // Platz für die Beschriftung, kein Umbruch
          segments: [
            for (final (v, text) in options)
              ButtonSegment(value: v, label: Text(text, maxLines: 1)),
          ],
          selected: {value},
          onSelectionChanged: (values) => onChanged(values.first),
        ),
      ),
      if (errorText != null)
        Padding(
          padding: const EdgeInsets.only(top: GcwMetrics.space4),
          child: Text(
            errorText!,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );

  /// Auswahlfeld; ab 13 Optionen oder mit `searchable` mit Suchfilter.
  Widget _picker() {
    final filter = searchable || options.length > 12;
    final menu = DropdownMenu<T>(
      key: const ValueKey('gcw_choice.picker'),
      expandedInsets: EdgeInsets.zero, // volle Breite wie ein Textfeld
      label: Text(label),
      initialSelection: value,
      enableFilter: filter,
      requestFocusOnTap: filter,
      errorText: errorText,
      menuHeight: 8 * GcwMetrics.minTap, // höchstens 8 Einträge sichtbar
      dropdownMenuEntries: [
        for (final (v, text) in options)
          DropdownMenuEntry(value: v, label: text),
      ],
      onSelected: (v) {
        if (v != null) onChanged(v);
      },
    );
    // `DropdownMenu` behält den gezeigten Text, wenn sich nur die
    // Beschriftungen ändern (Sprachwechsel). Neue Texte, neues Feld.
    return KeyedSubtree(
      key: ValueKey([for (final (_, text) in options) text].join('\n')),
      child: menu,
    );
  }
}
