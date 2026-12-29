/// Anzeige mit 7 Segmenten: das Tool.
library;

import '../../../domain/segment_display/segment_display.dart';
import '../../../src/tool.dart';
import '../_common/segment_display.dart';
import 'definition.dart';
import 'model.dart';

final class SevenSegmentsTool extends CodecTool<SegmentDisplayModel>
    with SegmentDisplayTool {
  const SevenSegmentsTool();

  @override
  ToolDefinition get definition => sevenSegmentsDefinition;

  @override
  Map<String, SegmentDisplayType> get types => sevenSegmentTypes;
}

ToolEntry createEntry() => const ToolEntry(SevenSegmentsTool());
