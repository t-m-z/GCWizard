/// `GcwFormulaRewrites`: Knöpfe unter einem Textfeld, die eine Formel aus einem
/// Listing rechenbar machen (`formulaRewrites` im Kern).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../tokens.dart';

class GcwFormulaRewrites extends StatelessWidget {
  const GcwFormulaRewrites({
    super.key,
    required this.controller,
    required this.locale,
  });

  final TextEditingController controller;
  final String locale;

  /// Ein Knopf, der nichts ändern würde, ist ausgegraut.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Wrap(
      spacing: GcwMetrics.space8,
      runSpacing: GcwMetrics.space8,
      children: [
        for (final (:label, :apply) in formulaRewrites)
          ActionChip(
            key: ValueKey('rewrite.$label'),
            label: Text(label),
            tooltip: tr(locale, 'field.rewrite'),
            onPressed: apply(controller.text) == controller.text
                ? null
                : () => controller.text = apply(controller.text),
          ),
      ],
    ),
  );
}
