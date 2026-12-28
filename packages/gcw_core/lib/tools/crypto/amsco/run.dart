/// AMSCO-Chiffre: das Tool. Es liefert den Text und das verwendete Gitter.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class AmscoTool extends CodecTool<AmscoModel> {
  const AmscoTool();

  @override
  ToolDefinition get definition => amscoDefinition;

  @override
  AmscoModel create(FieldValues values) => AmscoModel(
    values.text('input'),
    values.text('key'),
    oneCharStart: values.choice('first_entry') == amscoOne,
  );

  @override
  Result<ToolOutput> encode(AmscoModel model, RunContext ctx) =>
      _output(encodeAmsco(model));

  @override
  Result<ToolOutput> decode(AmscoModel model, RunContext ctx) =>
      _output(decodeAmsco(model));

  static Result<ToolOutput> _output(Result<AmscoResult> result) =>
      switch (result) {
        Err(:final error) => Err(error),
        Ok(value: (text: '', grid: _)) => const Ok(TextOutput('')),
        Ok(:final value) => Ok(
          SectionsOutput([
            (labelKey: 'result', output: TextOutput(value.text)),
            (labelKey: 'amsco.grid', output: TextOutput(value.grid)),
          ]),
        ),
      };
}

ToolEntry createEntry() => const ToolEntry(AmscoTool());
