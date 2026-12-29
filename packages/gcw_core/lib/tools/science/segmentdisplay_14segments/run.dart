/// Anzeige mit 14 Segmenten: das Tool.
library;

import '../../../domain/segment_display/segment_display.dart';
import '../../../src/tool.dart';
import '../_common/segment_display.dart';
import 'definition.dart';
import 'model.dart';

final class FourteenSegmentsTool extends CodecTool<SegmentDisplayModel>
    with SegmentDisplayTool {
  const FourteenSegmentsTool();

  @override
  ToolDefinition get definition => fourteenSegmentsDefinition;

  @override
  Map<String, SegmentDisplayType> get types => fourteenSegmentTypes;
}

ToolEntry createEntry() => const ToolEntry(FourteenSegmentsTool());
