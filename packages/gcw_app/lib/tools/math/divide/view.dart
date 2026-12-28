/// View des Tools `divide` (`CustomBody`, ADR-0047/0051): eigene Eingabe.
///
/// Liegt im App-Ordner des Tools (`gcw_app/lib/tools/<kategorie>/<id>/view.dart`,
/// BODY-012). Der Generator trägt sie in `custom_views.g.dart` ein (deferred);
/// niemand listet sie von Hand auf.
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/tokens.dart';
import '../../../src/views/tool_view.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const DivideView();

/// Beispiel für eine **eigene Eingabe** (`CustomKind.input`): `a ÷ b` in einer
/// Zeile. Die Felder sind die Standardfelder (`c.field`), nur anders angeordnet.
/// Bei wenig Platz oder großer Schrift steht alles untereinander (UI-016).
final class DivideView extends ToolViewBuilder {
  const DivideView();

  @override
  Widget? build(BuildContext context, ToolViewController c) => LayoutBuilder(
    key: const ValueKey('view.divide'),
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1.0);
      final sign = Padding(
        padding: const EdgeInsets.all(GcwMetrics.space8),
        child: Text('÷', style: Theme.of(context).textTheme.headlineMedium),
      );
      if (constraints.maxWidth >= 420 && scale <= 1.3) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: c.field('numerator')),
            Padding(padding: const EdgeInsets.only(top: 4), child: sign),
            Expanded(child: c.field('denominator')),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          c.field('numerator'),
          Center(child: sign),
          c.field('denominator'),
        ],
      );
    },
  );

  @override
  TabPreview? previewOf(Map<String, Object?> values, {required String title}) {
    final a = values['numerator'];
    final b = values['denominator'];
    if (a == null || b == null) return null;
    return TabPreview(title, subtitle: '$a ÷ $b', icon: 'math');
  }
}
