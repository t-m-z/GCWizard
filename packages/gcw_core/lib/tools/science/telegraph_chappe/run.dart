/// Flügeltelegraf von Claude Chappe (Frankreich, 1792): das Tool.
library;

import '../../../domain/optical_telegraphs/chappe_codes.dart';
import '../../../domain/optical_telegraphs/chappe_scene.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/telegraph.dart';
import 'definition.dart';
import 'model.dart';

final Telegraph _telegraph = (
  id: 'telegraph_chappe',
  input: chappeInput,
  scene: chappeScene,
);

final _codes = {
  'digits': chappeDigits,
  'numbers': chappeNumbers,
  'ascii': chappeAscii,
  'alphabet': chappeAlphabet,
};

final class ChappeTelegraphTool extends CodecTool<ChappeModel>
    implements HasDisplayInput {
  const ChappeTelegraphTool();

  @override
  ToolDefinition get definition => chappeTelegraphDefinition;

  @override
  ChappeModel create(FieldValues values) => (
    input: telegraphInput(values),
    code: _codes[values.choice('code')]!,
    numbers: values.choice('code') == 'numbers',
  );

  @override
  DisplayInput displayInput(Map<String, Object?> values) => chappeInput;

  @override
  Result<ToolOutput> encode(ChappeModel model, RunContext ctx) => Ok(
    telegraphSigns(
      _telegraph,
      model.numbers
          ? [
              for (final number in RegExp(r'\d+').allMatches(model.input))
                ?model.code.segmentsOf(number[0]!),
            ]
          : model.code.encode(model.input),
    ),
  );

  @override
  Result<ToolOutput> decode(ChappeModel model, RunContext ctx) => telegraphText(
    _telegraph,
    model.input,
    (displays) => model.numbers
        ? [
            for (final display in displays) readWith(model.code, [display]),
          ].join(' ')
        : readWith(model.code, displays),
  );
}

ToolEntry createEntry() => const ToolEntry(ChappeTelegraphTool());
