/// Gelbe Punkte von Farblaserdruckern (Xerox DocuColor): Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const machineIdentificationCodeDefinition = ToolDefinition(
  id: 'machine_identification_code',
  aliases: [ToolAlias('MachineIdentificationCode_machine_identification_code')],
  titleKey: 'tool.machine_identification_code',
  descriptionKey: 'machine_identification_code.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'dots',
      'machine_identification_code.dots',
      DisplayFieldKind(),
      // Die Trennspalte ist bei jedem Code gesetzt.
      defaultValue: '101102103104105106107',
    ),
  ]),
  keywords: ['machine_identification_code.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'Electronic Frontier Foundation',
      title: 'DocuColor Tracking Dot Decoding Guide',
      licenseType: ToolLicenseType.gpl2,
      sourceUrl: 'https://web.archive.org/web/20260930190056/https://w2.eff.org/Privacy/printers/docucolor/',
    ),
  ],
);
