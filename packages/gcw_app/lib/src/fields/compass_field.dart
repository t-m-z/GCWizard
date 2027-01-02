/// Peilung in Grad mit Auswahl der Himmelsrichtung (`DecimalFieldKind` mit
/// `compass`). Der Wert bleibt die Zahl im Feld.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

class GcwCompassField extends StatelessWidget {
  const GcwCompassField({
    super.key,
    required this.controller,
    required this.locale,
    required this.input,
  });

  final TextEditingController controller;
  final String locale;

  /// Baut das Zahlenfeld. Der Text nennt die Richtung zur eingegebenen Zahl.
  final Widget Function(String? direction) input;

  static String _number(double degrees) =>
      degrees == degrees.truncate() ? '${degrees.truncate()}' : '$degrees';

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      final degrees = double.tryParse(value.text.trim().replaceAll(',', '.'));
      final current = degrees == null ? null : compassPointAt(degrees);
      return Row(
        // Der Knopf bleibt neben dem Feld, auch mit Text darunter.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: input(
              current == null
                  ? null
                  : '${tr(locale, current.nameKey)} '
                        '(${tr(locale, current.symbolKey)})',
            ),
          ),
          PopupMenuButton<CompassPoint>(
            tooltip: tr(locale, 'compass.choose'),
            icon: const Icon(Icons.explore_outlined),
            initialValue: current,
            onSelected: (point) => controller.text = _number(point.degrees),
            itemBuilder: (context) => [
              for (final point in compassRose)
                PopupMenuItem(value: point, child: _item(context, point)),
            ],
          ),
        ],
      );
    },
  );

  Widget _item(BuildContext context, CompassPoint point) {
    // Haupt- und Nebenhimmelsrichtungen fallen beim Blättern auf.
    final main = point.degrees % 45 == 0;
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(GcwMetrics.minTap),
          child: Text(
            tr(locale, point.symbolKey),
            style: main ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        ),
        Expanded(child: Text(tr(locale, point.nameKey))),
        const SizedBox(width: GcwMetrics.space8),
        Text('${_number(point.degrees)}°'),
      ],
    );
  }
}
