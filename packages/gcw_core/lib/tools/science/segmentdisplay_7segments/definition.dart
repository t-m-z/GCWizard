/// Anzeige mit 7 Segmenten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const sevenSegmentsDefinition = ToolDefinition(
  id: 'segmentdisplay_7segments',
  aliases: [ToolAlias('SevenSegments_segmentdisplay_7segments')],
  titleKey: 'tool.segmentdisplay_7segments',
  descriptionKey: 'segmentdisplay_7segments.description',
  exampleKey: 'segmentdisplay_7segments.example',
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
        Choice('n12345678', 'segmentdisplay_7segments.n12345678'),
      ]),
      defaultValue: 'auto',
    ),
  ]),
  keywords: ['segmentdisplay.keywords'],
);
