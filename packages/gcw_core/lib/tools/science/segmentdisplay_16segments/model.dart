/// Anzeige mit 16 Segmenten: geprüfte Eingabe.
library;

import '../../../domain/segment_display/segment_display.dart';

/// Beschriftungen, die das Tool anbietet.
const sixteenSegmentTypes = {
  'standard': SegmentDisplayType.sixteen,
  'auto': SegmentDisplayType.sixteenAuto,
  'kmn_up_tsr': SegmentDisplayType.sixteenKmnUpTsr,
};
