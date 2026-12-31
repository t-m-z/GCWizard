/// Wellenform einer Tondatei: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const waveformDefinition = ToolDefinition(
  id: 'waveform',
  aliases: [ToolAlias('WaveForm_waveform')],
  titleKey: 'tool.waveform',
  descriptionKey: 'waveform.description',
  category: 'files',
  opensTools: ['hex_dump'],
  body: FormBody([
    FieldSpec(
      'file',
      'waveform.file',
      FileFieldKind(
        extensions: ['wav', 'mp3', 'ogg', 'oga', 'opus', 'flac', 'm4a', 'aac'],
        mimeTypes: ['audio/*'],
        sound: true,
        maxBytes: 52428800,
      ),
    ),
    FieldSpec(
      'threshold',
      'waveform.threshold',
      IntegerFieldKind(min: 1, max: 99),
      defaultValue: 50,
    ),
    FieldSpec(
      'dot',
      'waveform.dot',
      IntegerFieldKind(min: 0, max: 5000),
      defaultValue: 0,
    ),
  ]),
  keywords: ['waveform.keywords'],
);
