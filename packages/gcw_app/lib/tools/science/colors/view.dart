/// View des Tools `colors` (`CustomBody`, ADR-0047/0051): über den Feldern ein
/// Farbwähler aus drei Reglern.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/views/tool_view.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const ColorsView();

/// Die Regler lesen die Farbe aus den Feldern und schreiben sie als HSV zurück.
/// In HSV bleibt der Farbton auch bei Schwarz und Grau erhalten.
final class ColorsView extends ToolViewBuilder {
  const ColorsView();

  static const _parts = ['hue', 'saturation', 'value'];

  @override
  Widget? build(BuildContext context, ToolViewController c) => Column(
    key: const ValueKey('view.colors'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ListenableBuilder(
        listenable: Listenable.merge([c.form, c.form.textController('value')]),
        builder: (context, _) => _picker(context, c),
      ),
      const SizedBox(height: GcwMetrics.space8),
      c.field('space'),
      const SizedBox(height: GcwMetrics.space8),
      c.field('value'),
    ],
  );

  Widget _picker(BuildContext context, ToolViewController c) {
    final hsv = _hsv(c.values);
    final color = colorSpaceById('hsv').toRgb(hsv).rounded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: const ValueKey('colors.preview'),
          height: GcwMetrics.minTap,
          decoration: BoxDecoration(
            color: Color(color.argb),
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
        ),
        for (final (i, part) in _parts.indexed)
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(tr(c.locale, 'colors.picker_$part')),
              ),
              Expanded(
                flex: 5,
                child: Slider(
                  key: ValueKey('colors.$part'),
                  max: i == 0 ? 360 : 100,
                  value: hsv[i].clamp(0, i == 0 ? 360 : 100),
                  label: '${hsv[i].round()}',
                  semanticFormatterCallback: (value) => '${value.round()}',
                  onChanged: (value) {
                    final changed = [...hsv]..[i] = value.roundToDouble();
                    c.setValue('space', 'hsv');
                    c.setValue('value', changed.map(_text).join(', '));
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Ganze Zahlen ohne Nachkommastellen.
  static String _text(double value) => value == value.roundToDouble()
      ? '${value.round()}'
      : value.toStringAsFixed(2);

  /// Die eingegebene Farbe; Schwarz, solange die Eingabe nicht passt.
  static List<double> _hsv(Map<String, Object?> values) {
    final space = '${values['space']}', text = '${values['value'] ?? ''}';
    final read = readColor(space, text);
    return switch (read) {
      Ok(:final value) =>
        space == 'hsv' && !text.contains('#')
            ? readColorNumbers(text, 3)!
            : colorSpaceById('hsv').fromRgb(value),
      Err() => const [0, 0, 0],
    };
  }
}
