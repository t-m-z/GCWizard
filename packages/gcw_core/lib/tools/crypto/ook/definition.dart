/// Ook!, Brainf**k für Orang-Utans: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ookDefinition = ToolDefinition(
  id: 'ook',
  aliases: [ToolAlias('Ook_ook')],
  titleKey: 'tool.ook',
  descriptionKey: 'ook.description',
  exampleKey: 'ook.example',
  category: 'crypto',
  codec: true,
  codecLabels: CodecLabels.program,
  body: FormBody([
    FieldSpec('input', 'program.input', TextFieldKind(multiline: true)),
    FieldSpec(
      'program_input',
      'program.program_input',
      TextFieldKind(multiline: true),
      defaultValue: '',
      mode: 'decode',
    ),
  ]),
  keywords: ['program.keywords', 'ook.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Ook!',
      sourceUrl:
          'https://de.wikipedia.org/w/index.php?title=Ook!&oldid=223308865',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicensePortedCode(
      author: 'David Morgan-Mar',
      title: 'Ook!',
      sourceUrl: 'https://web.archive.org/web/20261017125148/https://www.dangermouse.net/esoteric/ook.html',
      licenseType: ToolLicenseType.freeToUse,
    ),
  ],
);
