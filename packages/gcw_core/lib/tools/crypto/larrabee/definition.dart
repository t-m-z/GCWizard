/// Larrabee-Chiffre, Vigenère mit Buchstaben für Ziffern: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const larrabeeDefinition = ToolDefinition(
  id: 'larrabee',
  aliases: [ToolAlias('Larrabee_larrabee')],
  titleKey: 'tool.larrabee',
  descriptionKey: 'larrabee.description',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'larrabee.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'larrabee.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['larrabee.keywords'],
  licenses: [
    ToolLicenseOnlineBook(
      author: 'Charles Hathaway Larrabee',
      title: 'CIPHER, LETTER AND TELEGRAPH CODE',
      sourceUrl: 'https://web.archive.org/web/20250328183717/https://people.duke.edu/~ng46/collections/larrabees-cipher-1884.pdf',
    ),
  ],
);
