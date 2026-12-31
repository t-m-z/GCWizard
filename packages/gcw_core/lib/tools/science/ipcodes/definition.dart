/// IP-Schutzarten nach IEC 60529 und ISO 20653: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ipcodesDefinition = ToolDefinition(
  id: 'ipcodes',
  aliases: [ToolAlias('IPCodes_ipcodes')],
  titleKey: 'tool.ipcodes',
  descriptionKey: 'ipcodes.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'position',
      'ipcodes.position',
      ChoiceFieldKind([
        Choice('solids', 'ipcodes.position_solids'),
        Choice('water', 'ipcodes.position_water'),
        Choice('access', 'ipcodes.position_access'),
        Choice('supplement', 'ipcodes.position_supplement'),
      ]),
      defaultValue: 'solids',
    ),
  ]),
  keywords: ['ipcodes.keywords'],
);
