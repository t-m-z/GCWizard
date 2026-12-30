/// Renderer für ein Koordinatenfeld (UI-023, COMP-001, EXT-022).
///
/// Formatwahl, Untertyp und Teilfelder kommen aus der Datenliste
/// `coordinateFormats`. Ein neues Format braucht keine Änderung hier: Es bringt
/// seine Teilfelder (`parts`) und Untertypen (`subtypes`) als Daten mit. Jedes
/// Koordinatenfeld eines Tools hat sein eigenes Format (UI-158).
library;

import 'package:flutter/services.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../location_port.dart';
import '../tokens.dart';
import '../tool_form.dart';
import '../ui_kit/gcw_coordinate_format_choice.dart';
import '../ui_kit/gcw_location_button.dart';

class GcwCoordinateField extends StatelessWidget {
  const GcwCoordinateField({
    super.key,
    required this.field,
    required this.form,
    required this.locale,
    required this.clipboard,
    this.location,
    this.errorText,
  });

  final FieldSpec field;
  final ToolForm form;
  final String locale;
  final ClipboardService clipboard;

  /// Eigener Standort; `null` = kein Knopf dafür.
  final LocationPort? location;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final format = form.coordinateFormat(field.id);
    final label = tr(locale, field.labelKey);
    // Eine Gruppe mit dem Namen des Feldes für Screenreader (UI-Spec 04).
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
              if (location case final location?)
                GcwLocationButton(
                  key: ValueKey('location:${field.id}'),
                  location: location,
                  locale: locale,
                  onLocated: (point) => form.moveCoordinate(field.id, point),
                ),
              IconButton(
                key: ValueKey('paste:${field.id}'),
                tooltip: tr(locale, 'coord.paste'),
                icon: const Icon(Icons.content_paste),
                onPressed: () => _paste(context),
              ),
            ],
          ),
          GcwCoordinateFormatChoice(
            locale: locale,
            label: tr(locale, 'coord.format'),
            format: format,
            subtype: form.coordinateSubtype(field.id),
            keyPrefix: 'field:${field.id}',
            onChanged: (chosen, subtype) => subtype == null
                ? form.setFormat(field.id, chosen)
                : form.setSubtype(field.id, subtype),
          ),
          const SizedBox(height: GcwMetrics.space8),
          if (format.parts.isEmpty)
            TextField(
              key: ValueKey('field:${field.id}'),
              controller: form.textController(field.id),
              maxLines: 2,
              minLines: 1,
              decoration: InputDecoration(
                labelText: label,
                errorText: errorText,
              ),
            )
          else ...[
            Wrap(
              spacing: GcwMetrics.space8,
              runSpacing: GcwMetrics.space8,
              children: [for (final part in format.parts) _part(part)],
            ),
            if (errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: GcwMetrics.space4),
                child: Text(
                  errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _part(CoordinatePart part) => SizedBox(
    width: part.numeric ? GcwMetrics.partMinWidth : GcwMetrics.partMinWidthText,
    child: TextField(
      key: ValueKey('field:${field.id}.${part.id}'),
      controller: form.textController('${field.id}.${part.id}'),
      keyboardType: part.numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: tr(locale, part.labelKey),
        isDense: true,
      ),
    ),
  );

  /// Erkennt das Format des eingefügten Textes und setzt Format und Wert
  /// (UI-159). Passen mehrere Formate, wählt der Nutzer (COMP-004).
  Future<void> _paste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    await clipboard.add(text); // Einfügen merkt sich den Wert (Maintainer)
    final hits = recognizeCoordinates(coordinateFormats, text);
    if (!context.mounted) return;
    final hit = switch (hits) {
      [] => null,
      [final only] => only,
      _ => await _choose(context, hits),
    };
    if (!context.mounted) return;
    if (hit != null) {
      form.setCoordinate(field.id, hit.format, hit.coordinate);
    } else if (hits.isEmpty) {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(tr(locale, 'coord.paste_none'))));
    }
  }

  Future<RecognizedCoordinate?> _choose(
    BuildContext context,
    List<RecognizedCoordinate> hits,
  ) => showDialog<RecognizedCoordinate>(
    context: context,
    builder: (dialog) => SimpleDialog(
      title: Text(tr(locale, 'coord.paste_choose')),
      children: [
        for (final hit in hits)
          SimpleDialogOption(
            key: ValueKey('paste.${hit.format.key}'),
            onPressed: () => Navigator.of(dialog).pop(hit),
            child: ListTile(
              title: Text(tr(locale, hit.format.titleKey)),
              subtitle: Text(
                hit.format.format(hit.coordinate, hit.format.options()),
              ),
            ),
          ),
      ],
    ),
  );
}
