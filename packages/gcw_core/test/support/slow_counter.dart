// Ein Tool nur für Tests: zählt bis `limit`, meldet dabei Fortschritt und
// Teilergebnisse und prüft den Abbruch. Kein Tool der App tut alles drei.
import 'package:gcw_core/gcw_core.dart';

const slowCounterEntry = ToolEntry(_SlowCounter());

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
