/// Codes für den Zustand von Eisflächen: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/ice_codes.dart';
import 'model.dart';

final class IcecodesTool extends CalcTool<IcecodesModel> {
  const IcecodesTool();

  @override
  ToolDefinition get definition => icecodesDefinition;

  @override
  IcecodesModel create(FieldValues values) => (code: values.choice('code'));

  @override
  Result<ToolOutput> run(IcecodesModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['icecodes.sign', 'icecodes.meaning'],
      [
        for (final (sign, meaning) in iceCodes[model.code]!) [sign, meaning],
      ],
      translatedColumns: const {1},
      sortTranslated: false,
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(IcecodesTool());
