/// Juno, Codetafel der DDR: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const junoDefinition = ToolDefinition(
  id: 'juno',
  aliases: [ToolAlias('Juno_juno')],
  titleKey: 'tool.juno',
  descriptionKey: 'juno.description',
  exampleKey: 'juno.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'juno.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'juno.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['juno.keywords'],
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
