/// Anzeige mit 16 Segmenten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const sixteenSegmentsDefinition = ToolDefinition(
  id: 'segmentdisplay_16segments',
  aliases: [ToolAlias('SixteenSegments_segmentdisplay_16segments')],
  titleKey: 'tool.segmentdisplay_16segments',
  descriptionKey: 'segmentdisplay_16segments.description',
  exampleKey: 'segmentdisplay_16segments.example',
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
        Choice('standard', 'segmentdisplay.standard'),
        Choice('auto', 'segmentdisplay.auto'),
        Choice('kmn_up_tsr', 'segmentdisplay_16segments.kmn_up_tsr'),
      ]),
      defaultValue: 'standard',
    ),
  ]),
  keywords: ['segmentdisplay.keywords'],
);
