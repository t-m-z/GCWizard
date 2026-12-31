/// Protocol Buffers lesen und schreiben: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const protocolbufferDefinition = ToolDefinition(
  id: 'protocolbuffer',
  aliases: [ToolAlias('ProtocolBuffer_protocolbuffer')],
  titleKey: 'tool.protocolbuffer',
  descriptionKey: 'protocolbuffer.description',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.read,
  body: FormBody([
    FieldSpec(
      'texts',
      'protocolbuffer.texts',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec(
      'input',
      'protocolbuffer.input',
      TextFieldKind(multiline: true),
      mode: 'decode',
    ),
  ]),
  keywords: ['protocolbuffer.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Google',
      title: 'Protocol Buffers: Encoding',
      sourceUrl: 'https://protobuf.dev/programming-guides/encoding/',
      licenseType: ToolLicenseType.ccBy4,
    ),
  ],
);
