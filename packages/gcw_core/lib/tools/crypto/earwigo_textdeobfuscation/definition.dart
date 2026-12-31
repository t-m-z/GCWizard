/// Verschleierte Texte aus Earwigo-Cartridges: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const earwigoTextdeobfuscationDefinition = ToolDefinition(
  id: 'earwigo_textdeobfuscation',
  aliases: [ToolAlias('EarwigoTextDeobfuscation_earwigo_textdeobfuscation')],
  titleKey: 'tool.earwigo_textdeobfuscation',
  descriptionKey: 'earwigo_textdeobfuscation.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.obfuscate,
  groups: ['group.wherigo'],
  body: FormBody([
    FieldSpec(
      'input',
      'earwigo_textdeobfuscation.input',
      TextFieldKind(multiline: true),
    ),
  ]),
  keywords: ['earwigo_textdeobfuscation.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Krevo',
      title: 'WherigoTools',
      licenseType: ToolLicenseType.mit,
      sourceUrl: 'https://github.com/Krevo/WherigoTools',
    ),
  ],
);
