/// Versteckte Daten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hiddendataDefinition = ToolDefinition(
  id: 'hiddendata',
  aliases: [ToolAlias('HiddenData_hiddendata')],
  titleKey: 'tool.hiddendata',
  descriptionKey: 'hiddendata.description',
  category: 'files',
  codec: true,
  codecLabels: CodecLabels.hide,
  opensTools: [
    'hex_dump',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
    'qr_code',
    'waveform',
  ],
  body: FormBody([
    FieldSpec('file', 'hiddendata.file', FileFieldKind(maxBytes: 26214400)),
    FieldSpec(
      'secret',
      'hiddendata.secret',
      FileFieldKind(maxBytes: 26214400, optional: true),
      mode: 'encode',
    ),
    FieldSpec(
      'text',
      'hiddendata.text',
      TextFieldKind(multiline: true),
      defaultValue: '',
      mode: 'encode',
    ),
  ]),
  keywords: ['hiddendata.keywords'],
);
