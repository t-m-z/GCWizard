/// Anzeige mit 14 Segmenten: geprüfte Eingabe.
library;

import '../../../domain/segment_display/segment_display.dart';

/// Beschriftungen, die das Tool anbietet.
const fourteenSegmentTypes = {
  'auto': SegmentDisplayType.fourteenAuto,
  'standard': SegmentDisplayType.fourteen,
  'hij_g1g2_mlk': SegmentDisplayType.fourteenHijG1g2Mlk,
  'pgh_nj_mlk': SegmentDisplayType.fourteenPghNjMlk,
  'kmn_g1g2_rst': SegmentDisplayType.fourteenKmnG1g2Rst,
  'ghj_pk_nmi': SegmentDisplayType.fourteenGhjPkNmi,
  'hjk_g1g2_nml': SegmentDisplayType.fourteenHjkG1g2Nml,
  'hjk_gm_qpn': SegmentDisplayType.fourteenHjkGmQpn,
};
