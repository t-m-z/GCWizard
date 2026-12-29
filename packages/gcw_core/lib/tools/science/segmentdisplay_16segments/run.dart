/// Anzeige mit 16 Segmenten: das Tool.
library;

import '../../../domain/segment_display/segment_display.dart';
import '../../../src/tool.dart';
import '../_common/segment_display.dart';
import 'definition.dart';
import 'model.dart';

final class SixteenSegmentsTool extends CodecTool<SegmentDisplayModel>
    with SegmentDisplayTool {
  const SixteenSegmentsTool();

  @override
  ToolDefinition get definition => sixteenSegmentsDefinition;

  @override
  Map<String, SegmentDisplayType> get types => sixteenSegmentTypes;
}

ToolEntry createEntry() => const ToolEntry(SixteenSegmentsTool());
