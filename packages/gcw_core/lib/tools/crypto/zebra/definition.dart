/// Zebra, Codetafel der DDR: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const zebraDefinition = ToolDefinition(
  id: 'zebra',
  aliases: [ToolAlias('Zebra_zebra')],
  titleKey: 'tool.zebra',
  descriptionKey: 'zebra.description',
  exampleKey: 'zebra.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'zebra.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'zebra.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['zebra.keywords'],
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
