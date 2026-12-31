/// Echo-Chiffre: Spiegelung im Kreis: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const echoDefinition = ToolDefinition(
  id: 'echo',
  aliases: [ToolAlias('Echo_echo')],
  titleKey: 'tool.echo',
  descriptionKey: 'echo.description',
  exampleKey: 'echo.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'echo.input', TextFieldKind(multiline: true)),
    FieldSpec('key', 'echo.key', TextFieldKind(), defaultValue: ''),
  ]),
  keywords: ['echo.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Oliver Kuhlemann (kryptografie.de)',
      title: 'Echo Chiffre',
      sourceUrl: 'https://web.archive.org/web/20250630084348/https://kryptografie.de/kryptografie/chiffre/echo-chiffre.htm',
    ),
  ],
);
