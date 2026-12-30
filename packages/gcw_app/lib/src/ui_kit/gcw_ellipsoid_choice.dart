/// Auswahl eines Bezugsellipsoids: bekannte Namen oder eigene Werte.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'gcw_dialogs.dart';

/// Name in der Sprache der App. Nur Himmelskörper haben eine Übersetzung.
String ellipsoidLabel(String locale, String name) =>
    name.startsWith('coords_ellipsoid_') ? tr(locale, name) : name;

class GcwEllipsoidChoice extends StatefulWidget {
  const GcwEllipsoidChoice({
    super.key,
    required this.locale,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String locale;

  /// Text wie in `Ellipsoid.tryParse`.
  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  State<GcwEllipsoidChoice> createState() => _GcwEllipsoidChoiceState();
}

class _GcwEllipsoidChoiceState extends State<GcwEllipsoidChoice> {
  static const _custom = '';

  /// Zählt die Dialoge für eigene Werte: Danach baut sich das Feld neu auf und
  /// zeigt wieder den gültigen Wert, auch nach „Abbrechen“.
  int _asked = 0;

  Future<void> _askCustom() async {
    final GcwEllipsoidChoice(:locale, :value, :onChanged) = widget;
    final before = Ellipsoid.tryParse(value) ?? Ellipsoid.wgs84;
    final text = await askText(
      context,
      locale: locale,
      title: tr(locale, 'coord.ellipsoid'),
      label: tr(locale, 'coord.ellipsoid_values'),
      help: tr(locale, 'coord.ellipsoid_help'),
      action: tr(locale, 'save'),
      initial: before.isKnown ? '' : before.name,
      check: (text) => Ellipsoid.tryParse(text) == null
          ? tr(locale, 'error_ellipsoid')
          : null,
    );
    if (mounted) setState(() => _asked++);
    if (text != null) onChanged(Ellipsoid.tryParse(text)!.name);
  }

  @override
  Widget build(BuildContext context) {
    final GcwEllipsoidChoice(:locale, :value, :onChanged) = widget;
    return DropdownButtonFormField<String>(
      key: ValueKey(('ellipsoid', value, _asked)),
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(
        labelText: tr(locale, 'coord.ellipsoid'),
        errorText: widget.errorText,
      ),
      items: [
        // Oben, denn darunter stehen über 70 Namen.
        DropdownMenuItem(
          value: _custom,
          child: Text(tr(locale, 'coord.ellipsoid_custom')),
        ),
        for (final name in [
          for (final ellipsoid in allEllipsoids) ellipsoid.name,
          if (ellipsoidByName(value) == null) value,
        ])
          DropdownMenuItem(
            value: name,
            child: Text(
              ellipsoidLabel(locale, name),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (name) => switch (name) {
        null => null,
        _custom => _askCustom(),
        _ => onChanged(name),
      },
    );
  }
}
