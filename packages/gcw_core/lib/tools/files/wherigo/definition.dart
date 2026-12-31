/// Wherigo-Cartridge auswerten: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const wherigoDefinition = ToolDefinition(
  id: 'wherigo',
  aliases: [ToolAlias('WherigoAnalyze_wherigo')],
  titleKey: 'tool.wherigo',
  descriptionKey: 'wherigo.description',
  category: 'files',
  // Eine große Cartridge braucht einige Sekunden.
  runMode: RunMode.manual,
  opensTools: ['coords_openmap', 'hex_dump'],
  body: CustomBody(CustomKind.output, [
    FieldSpec(
      'file',
      'wherigo.file',
      FileFieldKind(extensions: ['gwc'], maxBytes: 26214400),
    ),
  ]),
  keywords: ['wherigo.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'WFoundation',
      title: 'WF.Compiler',
      sourceUrl: 'https://web.archive.org/web/20240722202351/https://github.com/WFoundation/WF.Compiler',
      licenseType: ToolLicenseType.githubDefault,
    ),
    ToolLicensePortedCode(
      author: 'Hans Wessels',
      title: 'unluac',
      sourceUrl: 'https://web.archive.org/web/20261017122406/https://github.com/HansWessels/unluac',
      licenseType: ToolLicenseType.freeToUse,
      licenseUrl: 'https://web.archive.org/web/20261017122525/https://github.com/HansWessels/unluac?tab=License-1-ov-file',
    ),
  ],
);
