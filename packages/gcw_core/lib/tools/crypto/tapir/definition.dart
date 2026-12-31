/// Tapir, Codetafel der DDR: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const tapirDefinition = ToolDefinition(
  id: 'tapir',
  aliases: [ToolAlias('Tapir_tapir')],
  titleKey: 'tool.tapir',
  descriptionKey: 'tapir.description',
  exampleKey: 'tapir.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'tapir.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'tapir.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['tapir.keywords'],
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
