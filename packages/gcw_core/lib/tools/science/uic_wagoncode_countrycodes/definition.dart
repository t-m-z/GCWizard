/// Ländercodes der Eisenbahn: Metadaten.
library;

import '../../../src/tool.dart';

const uicWagoncodeCountrycodesDefinition = ToolDefinition(
  id: 'uic_wagoncode_countrycodes',
  aliases: [ToolAlias('UICWagonCodeCountryCodes_uic_wagoncode_countrycodes')],
  titleKey: 'tool.uic_wagoncode_countrycodes',
  descriptionKey: 'uic_wagoncode_countrycodes.description',
  exampleKey: 'uic_wagoncode_countrycodes.example',
  category: 'science',
  groups: ['group.uic'],
  body: FormBody([]),
  keywords: ['uic_wagoncode_countrycodes.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: '*.wikipedia.org and contributors',
      title: 'UIC Wagennummer',
      sourceUrl: 'https://de.wikipedia.org/w/index.php?title=UIC-Wagennummer&oldid=247540929',
      licenseType: ToolLicenseType.ccBySa4,
      licenseUrl: 'https://web.archive.org/web/20240718115628/https://creativecommons.org/licenses/by-sa/4.0/deed.de',
      customComment: 'incl. linked pages and different languages',
    ),
    ToolLicenseOfflineArticle(
      author: 'UIC - Union Internationale des Chemins de fer',
      title: 'UIC 438-X',
    ),
    ToolLicenseOnlineArticle(
      author: 'OTIF',
      title: 'ETV Kennzeichnung 2026',
      sourceUrl: 'https://otif.org/fileadmin/docs/LegalTexts/COTIF/TechnicalInteroperability/PrescriptionsOtherRules/BasedonAPTU/2026_ETV_Kennzeichnung-d-in_kraft.pdf',
    ),
  ],
);
