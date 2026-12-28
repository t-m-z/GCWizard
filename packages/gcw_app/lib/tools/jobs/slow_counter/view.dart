/// View des Tools `slow_counter` (`CustomBody`, ADR-0047/0051): eigene Ausgabe.
///
/// Liegt im App-Ordner des Tools (BODY-012); der Generator trägt sie in
/// `custom_views.g.dart` ein (deferred).
library;

import 'package:gcw_core/gcw_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../src/l10n.dart';
import '../../../src/tokens.dart';
import '../../../src/ui_kit/gcw_result.dart';
import '../../../src/views/tool_view.dart';

/// Einstieg für den Generator (BODY-012): liefert die View des Tools.
ToolViewBuilder createView() => const CounterOutputView();

/// Beispiel für eine **eigene Ausgabe** (`CustomKind.output`): großer Zähler.
/// Die Ausgabe bleibt eine `NumberOutput`; angezeigt wird `display`, kopiert
/// wird `copy` (OUT-003).
final class CounterOutputView extends ToolViewBuilder {
  const CounterOutputView();

  @override
  Widget? buildOutput(
    BuildContext context,
    ToolOutput output,
    ToolViewController c,
  ) {
    final theme = Theme.of(context);
    final copy = output.copy;
    return Card(
      key: const ValueKey('view.counter'),
      child: Padding(
        padding: const EdgeInsets.all(GcwMetrics.space16),
        child: Row(
          children: [
            const Icon(Icons.timer_outlined),
            const SizedBox(width: GcwMetrics.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(c.locale, 'slow_counter.counted'),
                    style: theme.textTheme.labelLarge,
                  ),
                  SelectableText(
                    output.display,
                    key: const ValueKey('result'),
                    style: theme.textTheme.displaySmall,
                  ),
                ],
              ),
            ),
            if (copy != null)
              IconButton(
                key: const ValueKey('gcw_copy'),
                tooltip: tr(c.locale, 'copy'),
                icon: const Icon(Icons.copy),
                onPressed: () =>
                    copyResultText(context, c.locale, c.clipboard, copy),
              ),
          ],
        ),
      ),
    );
  }
}
