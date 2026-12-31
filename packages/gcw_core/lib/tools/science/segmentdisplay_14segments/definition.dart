/// Anzeige mit 14 Segmenten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const fourteenSegmentsDefinition = ToolDefinition(
  id: 'segmentdisplay_14segments',
  aliases: [ToolAlias('FourteenSegments_segmentdisplay_14segments')],
  titleKey: 'tool.segmentdisplay_14segments',
  descriptionKey: 'segmentdisplay_14segments.description',
  exampleKey: 'segmentdisplay_14segments.example',
  category: 'science',
  codec: true,
  body: FormBody([
    FieldSpec(
      'input',
      'segmentdisplay.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'segments',
      'segmentdisplay.segments',
      DisplayFieldKind(),
      mode: 'decode',
    ),
    FieldSpec(
      'labels',
      'segmentdisplay.labels',
      ChoiceFieldKind([
        Choice('auto', 'segmentdisplay.auto'),
        Choice('standard', 'segmentdisplay.standard'),
        Choice('hij_g1g2_mlk', 'segmentdisplay_14segments.hij_g1g2_mlk'),
        Choice('pgh_nj_mlk', 'segmentdisplay_14segments.pgh_nj_mlk'),
        Choice('kmn_g1g2_rst', 'segmentdisplay_14segments.kmn_g1g2_rst'),
        Choice('ghj_pk_nmi', 'segmentdisplay_14segments.ghj_pk_nmi'),
        Choice('hjk_g1g2_nml', 'segmentdisplay_14segments.hjk_g1g2_nml'),
        Choice('hjk_gm_qpn', 'segmentdisplay_14segments.hjk_gm_qpn'),
      ]),
      defaultValue: 'auto',
    ),
  ]),
  keywords: ['segmentdisplay.keywords'],
);
