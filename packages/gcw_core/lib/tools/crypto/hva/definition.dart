/// HV A, Codetafeln der Auslandsspionage der DDR: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hvaDefinition = ToolDefinition(
  id: 'hva',
  aliases: [ToolAlias('HVA_hva')],
  titleKey: 'tool.hva',
  descriptionKey: 'hva.description',
  exampleKey: 'hva.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'hva.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'table',
      'hva.table',
      ChoiceFieldKind([
        Choice('1950', 'hva.table_1950'),
        Choice('1970', 'hva.table_1970'),
      ]),
      defaultValue: '1950',
    ),
    FieldSpec('key', 'hva.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['hva.keywords'],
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
