/// Jupiter, Codetafel der DDR: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const jupiterDefinition = ToolDefinition(
  id: 'jupiter',
  aliases: [ToolAlias('Jupiter_jupiter')],
  titleKey: 'tool.jupiter',
  descriptionKey: 'jupiter.description',
  exampleKey: 'jupiter.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'jupiter.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'jupiter.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['jupiter.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Jörg Drobick',
      title: 'Der SAS- und Chiffrierdienst (SCD) DDR Seit 1995 - Manuelle Chiffrierverfahren',
      licenseType: ToolLicenseType.nonCommercial,
      licenseUrl:
          'https://web.archive.org/web/20251207183924/https://scz.bplaced.net/',
      sourceUrl: 'https://web.archive.org/web/20251207183113/https://scz.bplaced.net/m.html',
    ),
  ],
);
