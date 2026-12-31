/// Welche Verfahren zu einem Hash passen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hashesIdentificationDefinition = ToolDefinition(
  id: 'hashes_identification',
  aliases: [ToolAlias('HashIdentification_hashes_identification')],
  titleKey: 'tool.hashes_identification',
  descriptionKey: 'hashes_identification.description',
  category: 'crypto',
  groups: ['group.hashes'],
  body: FormBody([
    FieldSpec('hash', 'hashes_identification.hash', TextFieldKind()),
  ]),
  keywords: ['hashes_identification.keywords'],
);
