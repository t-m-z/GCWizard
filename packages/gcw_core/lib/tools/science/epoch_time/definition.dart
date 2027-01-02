/// Unix- und Excel-Zeit: Metadaten einer Familie (TOOL-013). Beide zählen ab
/// einem festen Tag: Unix Sekunden seit 1970, Excel Tage seit 1900.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const epochTimeDefinition = ToolDefinition(
  id: 'epoch_time',
  aliases: [
    ToolAlias('unix_time', {'member': 'unix_time'}),
    ToolAlias('UnixTime_unix_time', {'member': 'unix_time'}),
    ToolAlias('excel_time', {'member': 'excel_time'}),
    ToolAlias('ExcelTime_excel_time', {'member': 'excel_time'}),
  ],
  titleKey: 'tool.epoch_time',
  descriptionKey: 'epoch_time.description',
  category: 'science',
  groups: ['group.dates'],
  codec: true,
  codecLabels: CodecLabels.date,
  body: FamilyBody(
    [
      Choice(
        'unix_time',
        'member.epoch_time_unix_time',
        descriptionKey: 'member.epoch_time_unix_time.description',
        exampleKey: 'member.epoch_time_unix_time.example',
        keywords: ['epoch_time.unix_time.keywords'],
      ),
      Choice(
        'excel_time',
        'member.epoch_time_excel_time',
        descriptionKey: 'member.epoch_time_excel_time.description',
        exampleKey: 'member.epoch_time_excel_time.example',
        keywords: ['epoch_time.excel_time.keywords'],
      ),
    ],
    [
      FieldSpec(
        'date',
        'epoch_time.date',
        DateTimeFieldKind(),
        defaultValue: '2000-01-01T00:00:00',
        mode: 'encode',
      ),
      FieldSpec(
        'timestamp',
        'epoch_time.timestamp',
        DecimalFieldKind(),
        mode: 'decode',
      ),
      timeZoneField,
    ],
  ),
  keywords: ['epoch_time.keywords'],
);
