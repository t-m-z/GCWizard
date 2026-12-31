/// Verschleierte Texte aus Urwigo-Cartridges: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const urwigoTextdeobfuscationDefinition = ToolDefinition(
  id: 'urwigo_textdeobfuscation',
  aliases: [ToolAlias('UrwigoTextDeobfuscation_urwigo_textdeobfuscation')],
  titleKey: 'tool.urwigo_textdeobfuscation',
  descriptionKey: 'urwigo_textdeobfuscation.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.obfuscate,
  groups: ['group.wherigo'],
  body: FormBody([
    FieldSpec(
      'dtable',
      'urwigo_textdeobfuscation.dtable',
      TextFieldKind(multiline: true),
    ),
    FieldSpec(
      'input',
      'urwigo_textdeobfuscation.input',
      TextFieldKind(multiline: true),
    ),
  ]),
  keywords: ['urwigo_textdeobfuscation.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Krevo',
      title: 'WherigoTools',
      licenseType: ToolLicenseType.mit,
      sourceUrl: 'https://github.com/Krevo/WherigoTools',
    ),
  ],
);
