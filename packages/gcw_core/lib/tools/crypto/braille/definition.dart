/// Braille und Fakoo: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const brailleDefinition = ToolDefinition(
  id: 'braille',
  aliases: [
    ToolAlias('Braille_braille'),
    ToolAlias('brailledotnumbers'),
    ToolAlias('BrailleDotNumbers_brailledotnumbers'),
  ],
  titleKey: 'tool.braille',
  descriptionKey: 'braille.description',
  exampleKey: 'braille.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec(
      'language',
      'braille.language',
      ChoiceFieldKind([
        Choice('simple', 'braille.simple'),
        Choice('german', 'braille.german'),
        Choice('english', 'braille.english'),
        Choice('french', 'braille.french'),
        Choice('euro', 'braille.euro'),
        Choice('fakoo', 'braille.fakoo'),
      ]),
      defaultValue: 'simple',
    ),
    FieldSpec(
      'input',
      'telegraph.text',
      TextFieldKind(multiline: true),
      mode: 'encode',
    ),
    FieldSpec('segments', 'braille.dots', DisplayFieldKind(), mode: 'decode'),
  ]),
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Braille',
      sourceUrl:
          'https://en.wikipedia.org/w/index.php?title=Braille&oldid=1355175549',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'English Braille',
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=English_Braille&oldid=1348642453',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Brailleschrift',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=Brailleschrift&oldid=267157120',
      licenseType: ToolLicenseType.ccBySa4,
    ),
    ToolLicenseOnlineArticle(
      author: 'Alexander Fakoó',
      title: 'FAKOO.DE',
      sourceUrl: 'https://web.archive.org/web/20240624043412/https://fakoo.de/fakoo.html',
      licenseType: ToolLicenseType.ccByNcNd4,
      licenseUrl: 'https://web.archive.org/web/20240415000000*/https://creativecommons.org/licenses/by-nc-nd/4.0/deed.de',
    ),
    ToolLicenseOnlineArticle(
      author: 'Alexander Fakoó',
      title: '9-Punkt-Decoder',
      sourceUrl: 'https://web.archive.org/web/20240415000000*/https://fakoo.de/fakoo/9-punkt-decoder.html',
      licenseType: ToolLicenseType.ccByNcNd4,
      licenseUrl: 'https://web.archive.org/web/20240415000000*/https://creativecommons.org/licenses/by-nc-nd/4.0/deed.de',
    ),
  ],
  keywords: ['braille.keywords'],
);
