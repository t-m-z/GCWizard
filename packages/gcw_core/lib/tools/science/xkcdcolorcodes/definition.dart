/// Farbnamen aus der xkcd-Umfrage: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const xkcdcolorcodesDefinition = ToolDefinition(
  id: 'xkcdcolorcodes',
  aliases: [ToolAlias('XKCDColorCodes_xkcdcolorcodes')],
  titleKey: 'tool.xkcdcolorcodes',
  descriptionKey: 'xkcdcolorcodes.description',
  category: 'science',
  groups: ['group.colors'],
  opensTools: ['colors'],
  body: FormBody([FieldSpec('search', 'colors.search', TextFieldKind())]),
  keywords: ['xkcdcolorcodes.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Randall Munroe (xkcd.com)',
      title: 'XKCD RGB Colors',
      licenseType: ToolLicenseType.publicDomain,
      licenseUrl: 'https://web.archive.org/web/20260101000112/https://creativecommons.org/publicdomain/zero/1.0/',
      sourceUrl: 'https://web.archive.org/web/20260702175112/https://xkcd.com/color/rgb.txt',
    ),
  ],
);
