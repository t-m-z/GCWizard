/// 535, Codetafel der Grenztruppen der DDR: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const code535Definition = ToolDefinition(
  id: 'code_535',
  aliases: [ToolAlias('535'), ToolAlias('Grenztruppen535_535')],
  titleKey: 'tool.code_535',
  descriptionKey: 'code_535.description',
  exampleKey: 'code_535.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'code_535.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'code_535.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['code_535.keywords'],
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
