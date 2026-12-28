/// Renderer für eine Mehrfachauswahl (UI-023, EXT-016).
///
/// Die Optionen sind `Choice`-Daten aus der Definition; die Darstellung ist
/// für alle Felder dieser Art gleich. Die Auswahl selbst hält `ToolForm`.
library;

import 'package:material_ui/material_ui.dart';
import 'package:gcw_core/gcw_core.dart';

import '../l10n.dart';

class GcwMultiSelectField extends StatelessWidget {
  const GcwMultiSelectField({
    super.key,
    required this.field,
    required this.options,
    required this.locale,
    required this.selected,
    required this.onChanged,
  });

  final FieldSpec field;
  final List<Choice> options;
  final String locale;
  final Set<String> selected;

  /// `checked` ist der neue Zustand der Option.
  final void Function(String option, bool checked) onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(locale, field.labelKey),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        for (final option in options)
          CheckboxListTile(
            key: ValueKey('field:${field.id}.${option.id}'),
            value: selected.contains(option.id),
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(tr(locale, option.labelKey)),
            onChanged: (checked) => onChanged(option.id, checked ?? false),
          ),
      ],
    );
  }
}
