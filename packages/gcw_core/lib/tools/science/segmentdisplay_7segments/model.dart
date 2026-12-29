/// Anzeige mit 7 Segmenten: geprüfte Eingabe.
library;

import '../../../domain/segment_display/segment_display.dart';

/// Beschriftungen, die das Tool anbietet.
const sevenSegmentTypes = {
  'auto': SegmentDisplayType.sevenAuto,
  'standard': SegmentDisplayType.seven,
  'n12345678': SegmentDisplayType.seven12345678,
};
