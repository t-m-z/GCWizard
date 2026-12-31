/// Halterkürzel (VKM) suchen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const uicWagoncodeVkmDefinition = ToolDefinition(
  id: 'uic_wagoncode_vkm',
  aliases: [ToolAlias('UICWagonCodeVKM_uic_wagoncode_vkm')],
  titleKey: 'tool.uic_wagoncode_vkm',
  descriptionKey: 'uic_wagoncode_vkm.description',
  exampleKey: 'uic_wagoncode_vkm.example',
  category: 'science',
  groups: ['group.uic'],
  body: FormBody([
    FieldSpec('search', 'uic_wagoncode_vkm.search', TextFieldKind()),
  ]),
  keywords: ['uic_wagoncode_vkm.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'ERA - European Railway Agency',
      title: 'Application Guide for Vehicle Keeper Marking Code (VKM) Register',
      sourceUrl: 'https://web.archive.org/web/20240819164253/https://www.era.europa.eu/system/files/2022-11/Application%20guide%20for%20VKM%20Register.pdf?t=1724057016',
      year: 2014,
      month: 4,
      day: 1,
    ),
    ToolLicenseFile(
      author: 'ERA - European Railway Agency',
      title: '168th list of VKMs',
      year: 2024,
      month: 3,
      sourceUrl: 'https://web.archive.org/save/https://www.era.europa.eu/system/files/2024-03/IU-VKM-publiclist-168.xls',
      licenseType: ToolLicenseType.publicDomain,
    ),
  ],
);
