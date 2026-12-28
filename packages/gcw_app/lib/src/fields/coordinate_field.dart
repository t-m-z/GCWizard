/// Renderer für ein Koordinatenfeld (UI-023, COMP-001, EXT-022).
///
/// Formatwahl, Untertyp und Teilfelder kommen aus der Datenliste
/// `coordinateFormats`. Ein neues Format braucht keine Änderung hier: Es bringt
/// seine Teilfelder (`parts`) und Untertypen (`subtypes`) als Daten mit.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import '../l10n.dart';
import '../tokens.dart';
import '../tool_form.dart';

class GcwCoordinateField extends StatelessWidget {
  const GcwCoordinateField({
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
    final format = coordinateFormatByKey(form.format)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('field:format'),
          isExpanded: true,
          initialValue: form.format,
          decoration: InputDecoration(labelText: tr(locale, 'coord.format')),
          items: [
            for (final item in coordinateFormats)
              DropdownMenuItem(
                value: item.key,
                child: Text(
                  tr(locale, item.titleKey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) form.setFormat(value);
          },
        ),
        // Untertyp (z. B. GK1–GK5) kommt ebenfalls aus dem Format.
        if (format.subtypes.isNotEmpty) ...[
          const SizedBox(height: GcwMetrics.space8),
          DropdownButtonFormField<String>(
            key: ValueKey('field:subtype.${form.format}'),
            isExpanded: true,
            initialValue: form.subtype,
            decoration: InputDecoration(labelText: tr(locale, 'coord.subtype')),
            items: [
              for (final item in format.subtypes)
                DropdownMenuItem(value: item, child: Text(item.toUpperCase())),
            ],
            onChanged: (value) {
              if (value != null) form.setSubtype(value);
            },
          ),
        ],
        const SizedBox(height: GcwMetrics.space8),
        if (format.parts.isEmpty)
          TextField(
            key: ValueKey('field:${field.id}'),
            controller: form.textController(field.id),
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              labelText: tr(locale, field.labelKey),
              errorText: errorText,
            ),
          )
        else
          Wrap(
            spacing: GcwMetrics.space8,
            runSpacing: GcwMetrics.space8,
            children: [
              for (final part in format.parts)
                SizedBox(
                  width: part.numeric
                      ? GcwMetrics.partMinWidth
                      : GcwMetrics.partMinWidthText,
                  child: TextField(
                    key: ValueKey('field:${field.id}.${part.id}'),
                    controller: form.textController('${field.id}.${part.id}'),
                    keyboardType: part.numeric
                        ? TextInputType.number
                        : TextInputType.text,
                    decoration: InputDecoration(
                      labelText: tr(locale, part.labelKey),
                      isDense: true,
                    ),
                  ),
                ),
              if (errorText != null)
                Text(
                  errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
      ],
    );
  }
}
