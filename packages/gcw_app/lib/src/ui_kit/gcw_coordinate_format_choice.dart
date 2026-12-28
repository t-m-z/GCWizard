/// Auswahl eines Koordinatenformats mit Untertyp (UI-158, TL-117). Die Liste
/// kommt aus dem Kern; dieses Widget kennt kein Format beim Namen (UI-160).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

class GcwCoordinateFormatChoice extends StatelessWidget {
  const GcwCoordinateFormatChoice({
    super.key,
    required this.locale,
    required this.label,
    required this.format,
    required this.subtype,
    required this.keyPrefix,
    required this.onChanged,
  });

  final String locale;
  final String label;
  final CoordinateFormatInfo format;
  final String? subtype;

  /// Anfang der Widget-Schlüssel: `<prefix>.format`, `<prefix>.subtype`.
  final String keyPrefix;
  final void Function(CoordinateFormatInfo format, String? subtype) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: GcwMetrics.space8),
      DropdownButtonFormField<String>(
        // Der Schlüssel enthält den Wert: Setzt das Einfügen ein anderes
        // Format, baut sich das Feld mit ihm neu auf.
        key: ValueKey('$keyPrefix.format.${format.key}'),
        isExpanded: true,
        initialValue: format.key,
        decoration: InputDecoration(labelText: label),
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
        onChanged: (key) {
          if (key != null) onChanged(coordinateFormatByKey(key)!, null);
        },
      ),
      if (format.subtypes.isNotEmpty) ...[
        const SizedBox(height: GcwMetrics.space8),
        DropdownButtonFormField<String>(
          key: ValueKey('$keyPrefix.subtype.${format.key}'),
          isExpanded: true,
          initialValue: subtype,
          decoration: InputDecoration(labelText: tr(locale, 'coord.subtype')),
          items: [
            for (final item in format.subtypes)
              DropdownMenuItem(
                value: item.key,
                child: Text(
                  tr(locale, item.titleKey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (key) {
            if (key != null) onChanged(format, key);
          },
        ),
      ],
    ],
  );
}
