/// Ave-Maria-Code: Metadaten (TOOL-002). Ein lateinisches Wort je Buchstabe.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const aveMariaDefinition = ToolDefinition(
  id: 'avemaria',
  aliases: [ToolAlias('AveMaria_avemaria')],
  titleKey: 'tool.avemaria',
  descriptionKey: 'avemaria.description',
  exampleKey: 'avemaria.example',
  category: 'crypto',
  codec: true,
  body: FormBody([
    FieldSpec('input', 'avemaria.input', TextFieldKind(multiline: true)),
  ]),
  keywords: ['avemaria.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Johannes Trithemius',
      licenseType: ToolLicenseType.ccBySa4,
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Johannes_Trithemius&oldid=1228861699',
    ),
    ToolLicenseOnlineArticle(
      author: 'en.wikipedia.org and contributors',
      title: 'Polygraphia (book)',
      licenseType: ToolLicenseType.ccBySa4,
      sourceUrl: 'https://en.wikipedia.org/w/index.php?title=Polygraphia_(book)&oldid=1217884545',
    ),
    ToolLicenseOnlineBook(
      author: 'Johannes Trithemius',
      title: 'Polygraphiae libri sex, Ioannis Trithemii abbatis Peapolitani, quondam Spanheimensis, ad Maximilianum Caesarem',
      sourceUrl: 'https://web.archive.org/web/20261017122804/https://www.loc.gov/resource/rbc.2009fabyan12345/',
    ),
  ],
);
