/// Hexadezimal- oder Binärzahlen in eine Datei: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hexstring2fileDefinition = ToolDefinition(
  id: 'hexstring2file',
  aliases: [ToolAlias('HexString2File_hexstring2file')],
  titleKey: 'tool.hexstring2file',
  descriptionKey: 'hexstring2file.description',
  exampleKey: 'hexstring2file.example',
  category: 'files',
  opensTools: [
    'hex_dump',
    'hiddendata',
    'exif',
    'image_colorcorrections',
    'image_fliprotate',
    'qr_code',
    'waveform',
  ],
  body: FormBody([
    FieldSpec('input', 'hexstring2file.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'digits',
      'hexstring2file.digits',
      ChoiceFieldKind([
        Choice('auto', 'hexstring2file.digits_auto'),
        Choice('hex', 'hexstring2file.digits_hex'),
        Choice('binary', 'hexstring2file.digits_binary'),
      ]),
      defaultValue: 'auto',
    ),
  ]),
  keywords: ['hexstring2file.keywords'],
);
