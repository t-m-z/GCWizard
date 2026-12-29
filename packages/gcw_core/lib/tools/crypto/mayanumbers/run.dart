/// Maya-Zahlen: das Tool.
library;

import '../../../src/tool.dart';
import '../_common/maya_signs.dart';
import '../_common/number_signs.dart';
import 'definition.dart';

import 'model.dart';

final class MayaNumbersTool extends CodecTool<MayaNumbersModel>
    with NumberSignsTool {
  const MayaNumbersTool();

  @override
  ToolDefinition get definition => mayanumbersDefinition;

  @override
  NumberSigns get signs => mayaSigns;
}

ToolEntry createEntry() => const ToolEntry(MayaNumbersTool());
