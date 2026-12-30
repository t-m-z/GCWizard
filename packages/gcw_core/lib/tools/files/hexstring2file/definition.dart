/// Hexadezimal- oder Binärzahlen in eine Datei: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hexstring2fileDefinition = ToolDefinition(
  id: 'hexstring2file',
  aliases: [ToolAlias('HexString2File_hexstring2file')],
  titleKey: 'tool.hexstring2file',
  category: 'files',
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
