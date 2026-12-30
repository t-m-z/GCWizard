// Ein Tool nur für Tests: zählt bis `limit`, meldet dabei Fortschritt und
// Teilergebnisse und prüft den Abbruch. Gleich wie im Kern: Tests eines Pakets
// sehen die Helfer eines anderen nicht.
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/gcw_core.dart';

const slowCounterEntry = ToolEntry(_SlowCounter());

/// Alle Tools und der Zähler. Eine Top-Level-Funktion, weil sie in den Isolate
/// gesendet wird.
List<ToolEntry> testCatalog() => [...toolEntries, slowCounterEntry];

final class _SlowCounter extends CalcTool<int> {
  const _SlowCounter();

  @override
  ToolDefinition get definition => const ToolDefinition(
    id: 'test_slow_counter',
    titleKey: 'tool.test_slow_counter',
    category: 'test',
    runMode: RunMode.manual,
    body: FormBody([FieldSpec('limit', 'limit', IntegerFieldKind(min: 1))]),
  );

  @override
  int create(FieldValues values) => values.integer('limit');

  @override
  Future<Result<ToolOutput>> run(int model, RunContext ctx) async {
    for (var i = 0; i < model; i++) {
      if (i % 1000 != 0) continue;
      ctx.progress(i, model);
      ctx.partial(NumberOutput(i));
      await ctx.checkpoint();
    }
    return Ok(NumberOutput(model));
  }
}
