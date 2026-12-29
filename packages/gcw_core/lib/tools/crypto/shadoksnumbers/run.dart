/// Zahlen der Schadoks: das Tool.
library;

import '../../../src/output.dart';
import '../../../src/tool.dart';
import '../_common/number_signs.dart';
import 'definition.dart';
import 'logic/shadoks_signs.dart';
import 'model.dart';

final class ShadoksNumbersTool extends CodecTool<ShadoksNumbersModel>
    with NumberSignsTool {
  const ShadoksNumbersTool();

  @override
  ToolDefinition get definition => shadoksnumbersDefinition;

  @override
  NumberSigns get signs => shadoksSigns;

  @override
  List<({String labelKey, ToolOutput output})> more(List<int> digits) => [
    (
      labelKey: 'shadoksnumbers.words',
      output: TextOutput(shadoksWords(digits)),
    ),
  ];
}

ToolEntry createEntry() => const ToolEntry(ShadoksNumbersTool());
