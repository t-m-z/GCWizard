/// Datum und Uhrzeit (`DateTimeFieldKind`, UI-139/141/143): sechs Zahlenfelder,
/// ohne Uhrzeit drei.
///
/// Zahlenfelder statt des Auswahldialogs von Flutter, weil Rätseldaten oft
/// außerhalb seines Bereichs liegen. Datum und Uhrzeit bilden je eine Zeile,
/// die bei wenig Platz oder großer Schrift umbricht.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';
import '../tool_form.dart';

class GcwDateTimeField extends StatelessWidget {
  const GcwDateTimeField({
    super.key,
    required this.field,
    required this.form,
    required this.locale,
    this.errorText,
  });

  final FieldSpec field;
  final ToolForm form;
  final String locale;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = tr(locale, field.labelKey);
    // Eine Gruppe mit dem Namen des Feldes für Screenreader (UI-Spec 04).
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        key: ValueKey('field:${field.id}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(label, style: theme.textTheme.labelLarge),
          ),
          const SizedBox(height: GcwMetrics.space8),
          _row(const ['datetime.year', 'datetime.month', 'datetime.day']),
          if (field.kind case DateTimeFieldKind(time: true)) ...[
            const SizedBox(height: GcwMetrics.space8),
            _row(const ['datetime.hour', 'datetime.minute', 'datetime.second']),
          ],
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: GcwMetrics.space4),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(List<String> labelKeys) => Wrap(
    spacing: GcwMetrics.space8,
    runSpacing: GcwMetrics.space8,
    children: [
      for (final labelKey in labelKeys)
        _part(labelKey.split('.').last, tr(locale, labelKey)),
    ],
  );

  Widget _part(String part, String label) => SizedBox(
    width: GcwMetrics.partMinWidth,
    child: TextField(
      key: ValueKey('field:${field.id}.$part'),
      controller: form.textController('${field.id}.$part'),
      // Nur das Jahr darf negativ sein.
      keyboardType: TextInputType.numberWithOptions(signed: part == 'year'),
      decoration: InputDecoration(labelText: label, isDense: true),
    ),
  );
}
