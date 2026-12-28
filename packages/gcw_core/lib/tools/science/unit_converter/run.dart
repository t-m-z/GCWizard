/// Einheiten-Umrechner: rechnet über die Basiseinheit der Kategorie.
///
/// Andere Tools nutzen dieselben Daten direkt: ein Feld `UnitFieldKind` plus
/// `convertUnit` aus `src/units.dart`. Dieses Tool ist nur die sichtbare
/// Oberfläche dazu – die Einheiten gehören dem Erweiterungspunkt.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import '../../../src/units.dart';
import '../../../unit_registry.g.dart';
import 'definition.dart';
import 'model.dart';

final class UnitConverterTool extends CalcTool<UnitConverterModel> {
  const UnitConverterTool();

  @override
  ToolDefinition get definition => unitConverterDefinition;

  @override
  UnitConverterModel create(FieldValues values) => UnitConverterModel(
    values.choice('category'),
    values.decimal('value'),
    values.unit('from'),
    values.unit('to'),
  );

  @override
  Result<ToolOutput> run(UnitConverterModel model, RunContext ctx) {
    // Kategorie und Einheiten sind geprüft; `firstWhere` findet sie sicher.
    final category = unitCategories.firstWhere((c) => c.key == model.category);
    final from = category.unitByKey(model.from);
    final to = category.unitByKey(model.to);
    return Ok(NumberOutput(convertUnit(model.value, from, to)));
  }
}

ToolEntry createEntry() => const ToolEntry(UnitConverterTool());
