/// Mehrfrequenzwahl: Tasten und ihre zwei Töne: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const dtmfDefinition = ToolDefinition(
  id: 'dtmf',
  aliases: [ToolAlias('DTMF_dtmf')],
  titleKey: 'tool.dtmf',
  descriptionKey: 'dtmf.description',
  exampleKey: 'dtmf.example',
  category: 'science',
  codec: true,
  opensTools: ['waveform', 'hex_dump'],
  body: FormBody([
    FieldSpec('input', 'dtmf.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['dtmf.keywords'],
);
