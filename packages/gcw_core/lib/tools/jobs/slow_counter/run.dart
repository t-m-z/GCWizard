/// Langsamer Zähler: ein normales `CalcTool` mit `run`.
///
/// Für Einsteiger:
/// - `async` + `await ctx.checkpoint()` ist alles, was ein langsames Tool tun
///   muss. Der Haltepunkt gibt dem Event-Loop alle ca. 8 ms Luft (im Browser
///   gibt es nur einen Thread) und wirft nach einem Abbruch `RunCancelled`.
///   Abbrechen kostet das Tool keinen weiteren Code (RUN-007).
/// - `ctx.progress(done, total)` meldet Fortschritt. Der Rahmen zeigt ihn erst
///   nach 500 ms; ein schneller Lauf bleibt unsichtbar (RUN-013).
/// - `ctx.partial(output)` meldet ein Teilergebnis (RUN-031): hier der
///   bisherige Zählerstand. Der Rahmen zeigt es, solange der Lauf sichtbar
///   läuft; nach `RunDone` gilt nur das Endergebnis, nach Abbruch verschwindet
///   es (RUN-032).
/// - Die Signatur ist die aller Tools: Würde der Algorithmus schneller, ändert
///   sich nichts außer dem Körper (RUN-008).
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SlowCounterTool extends CalcTool<SlowCounterModel> {
  const SlowCounterTool();

  @override
  ToolDefinition get definition => slowCounterDefinition;

  @override
  SlowCounterModel create(FieldValues values) =>
      SlowCounterModel(values.integer('limit'));

  @override
  Future<Result<ToolOutput>> run(SlowCounterModel model, RunContext ctx) async {
    final total = model.limit;
    for (var i = 0; i < total; i++) {
      if (i % 1000 == 0) {
        ctx.progress(i, total); // Fortschritt melden
        ctx.partial(NumberOutput(i)); // Teilergebnis: bisheriger Zählerstand
        await ctx.checkpoint(); // Luft holen, Abbruch prüfen
      }
      // Etwas Rechenarbeit, damit der Lauf nicht sofort fertig ist.
      var h = i;
      for (var k = 0; k < 8; k++) {
        h = (h * 31 + k) & 0x7fffffff;
      }
    }
    return Ok(NumberOutput(total));
  }
}

ToolEntry createEntry() => const ToolEntry(SlowCounterTool());
