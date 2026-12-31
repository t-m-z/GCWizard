/// UIC-Wagennummer entschlüsseln: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const uicWagoncodeDefinition = ToolDefinition(
  id: 'uic_wagoncode',
  aliases: [ToolAlias('UICWagonCode_uic_wagoncode')],
  titleKey: 'tool.uic_wagoncode',
  descriptionKey: 'uic_wagoncode.description',
  exampleKey: 'uic_wagoncode.example',
  category: 'science',
  groups: ['group.uic'],
  body: FormBody([FieldSpec('number', 'uic.number', TextFieldKind())]),
  keywords: ['uic_wagoncode.keywords'],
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
      author: 'ERA - European Union Agency for Railways',
      title: 'Assignment of EVN, Appendix 6',
      sourceUrl: 'https://www.era.europa.eu/system/files/2022-11/Assignment%20of%20EVN%20-%20Appendix%206%20Part%2010.pdf',
    ),
    ToolLicenseOnlineArticle(
      author: 'OTIF',
      title: 'ETV Kennzeichnung 2026',
      sourceUrl: 'https://otif.org/fileadmin/docs/LegalTexts/COTIF/TechnicalInteroperability/PrescriptionsOtherRules/BasedonAPTU/2026_ETV_Kennzeichnung-d-in_kraft.pdf',
    ),
    ToolLicenseOnlineArticle(
      author: 'Svetlana Limberg (bahndienstwagen-online.de)',
      title: 'Spezialfahrzeuge nach dem UIC/OSShD-Kodex 438-4',
      sourceUrl: 'https://web.archive.org/web/20240819155713/http://www.bahndienstwagen-online.de/bahn/BDW/NVR438_4/nvr0.html',
    ),
  ],
);
