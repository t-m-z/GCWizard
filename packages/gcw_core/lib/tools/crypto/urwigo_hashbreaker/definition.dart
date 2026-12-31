/// Antworten zu Hashwerten aus Urwigo-Cartridges: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const urwigoHashbreakerDefinition = ToolDefinition(
  id: 'urwigo_hashbreaker',
  aliases: [ToolAlias('UrwigoHashBreaker_urwigo_hashbreaker')],
  titleKey: 'tool.urwigo_hashbreaker',
  descriptionKey: 'urwigo_hashbreaker.description',
  exampleKey: 'urwigo_hashbreaker.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.hash,
  groups: ['group.wherigo'],
  body: FormBody([
    FieldSpec(
      'text',
      'urwigo_hashbreaker.text',
      TextFieldKind(),
      mode: 'encode',
    ),
    FieldSpec(
      'hash',
      'urwigo_hashbreaker.hash',
      IntegerFieldKind(min: 0, max: 65534),
      mode: 'decode',
    ),
  ]),
  keywords: ['urwigo_hashbreaker.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Krevo',
      title: 'WherigoTools',
      licenseType: ToolLicenseType.mit,
      sourceUrl: 'https://github.com/Krevo/WherigoTools',
    ),
  ],
);
