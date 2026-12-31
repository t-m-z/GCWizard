/// Morsecode: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const morseDefinition = ToolDefinition(
  id: 'morse',
  aliases: [ToolAlias('Morse_morse')],
  titleKey: 'tool.morse',
  descriptionKey: 'morse.description',
  exampleKey: 'morse.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'morse.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'code',
      'morse.code',
      ChoiceFieldKind([
        Choice('itu', 'morse.code_itu'),
        Choice('patent1838', 'morse.code_patent1838'),
        Choice('vail1844', 'morse.code_vail1844'),
        Choice('gerke', 'morse.code_gerke'),
        Choice('steinheil', 'morse.code_steinheil'),
      ]),
      defaultValue: 'itu',
    ),
  ]),
  keywords: ['morse.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Morse',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Morse_code&oldid=1235898565',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
