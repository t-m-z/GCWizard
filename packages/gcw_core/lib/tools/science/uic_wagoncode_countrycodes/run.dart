/// Ländercodes der Eisenbahn: das Tool.
library;

import '../../../domain/uic/countries.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UicWagoncodeCountrycodesTool
    extends CalcTool<UicWagoncodeCountrycodesModel> {
  const UicWagoncodeCountrycodesTool();

  @override
  ToolDefinition get definition => uicWagoncodeCountrycodesDefinition;

  @override
  UicWagoncodeCountrycodesModel create(FieldValues values) => ();

  @override
  Result<ToolOutput> run(UicWagoncodeCountrycodesModel model, RunContext ctx) =>
      Ok(
        TableOutput(
          const ['uic.country', 'uic.digits', 'uic.letters'],
          [
            for (final (:number, :nameKey, :letters) in uicCountries)
              [nameKey, number, letters],
          ],
          translatedColumns: const {0},
        ),
      );
}

ToolEntry createEntry() => const ToolEntry(UicWagoncodeCountrycodesTool());
