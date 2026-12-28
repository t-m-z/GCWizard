/// Division: ein `CalcTool` – eine Berechnung, ein Ergebnis.
///
/// Der Fehler „Division durch Null“ ist ein **erwarteter** Fehler. Er wird als
/// Wert zurückgegeben (`Err`), nicht geworfen und nie als stille `0` versteckt
/// (ERR-002, ERR-004). Die UI entscheidet, wie sie ihn zeigt (ERR-006).
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/run_contract.dart';
import '../../../src/result.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class DivideTool extends CalcTool<DivideModel> {
  const DivideTool();

  @override
  ToolDefinition get definition => divideDefinition;

  @override
  DivideModel create(FieldValues values) =>
      DivideModel(values.decimal('numerator'), values.decimal('denominator'));

  @override
  Result<ToolOutput> run(DivideModel model, RunContext ctx) {
    if (model.denominator == 0) {
      return const Err(
        AppException('error_divide_by_zero', fields: {'field': 'denominator'}),
      );
    }
    return Ok(NumberOutput(model.numerator / model.denominator));
  }
}

ToolEntry createEntry() => const ToolEntry(DivideTool());
