/// Babylonische Zahlen: das Tool.
library;

import '../../../src/tool.dart';
import '../_common/number_signs.dart';
import 'definition.dart';
import 'logic/babylon_signs.dart';
import 'model.dart';

final class BabylonNumbersTool extends CodecTool<BabylonNumbersModel>
    with NumberSignsTool {
  const BabylonNumbersTool();

  @override
  ToolDefinition get definition => babylonnumbersDefinition;

  @override
  NumberSigns get signs => babylonSigns;
}

ToolEntry createEntry() => const ToolEntry(BabylonNumbersTool());
