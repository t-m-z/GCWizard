/// Koordinatenformat: Parsen über die Formatliste (TL-116–119, EXT-022).
///
/// Das Tool kennt kein einziges Format beim Namen: Der Kern hat das gewählte
/// Format schon geprüft, die App zeigt das Ergebnis in jedem anderen.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class CoordinateFormatTool extends CalcTool<CoordinateModel> {
  const CoordinateFormatTool();

  @override
  ToolDefinition get definition => coordinateFormatDefinition;

  @override
  CoordinateModel create(FieldValues values) =>
      CoordinateModel(values.coordinate('input'));

  @override
  Result<ToolOutput> run(CoordinateModel model, RunContext ctx) =>
      switch (model.input.read()) {
        Ok(:final value) => Ok(CoordinateOutput(value)),
        Err(:final error) => Err(error),
      };
}

ToolEntry createEntry() => const ToolEntry(CoordinateFormatTool());
