/// EIA-96-Codes auf SMD-Widerständen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const resistorEia96Definition = ToolDefinition(
  id: 'resistor_eia96',
  aliases: [ToolAlias('ResistorEIA96_resistor_eia96')],
  titleKey: 'tool.resistor_eia96',
  descriptionKey: 'resistor_eia96.description',
  category: 'science',
  groups: ['group.resistors'],
  body: FormBody([
    FieldSpec(
      'code',
      'resistor_eia96.code',
      IntegerFieldKind(min: 1, max: 96),
      defaultValue: 1,
    ),
    FieldSpec(
      'multiplier',
      'resistor_eia96.multiplier',
      ChoiceFieldKind([
        Choice('z', 'resistor_eia96.multiplier_z'),
        Choice('y', 'resistor_eia96.multiplier_y'),
        Choice('x', 'resistor_eia96.multiplier_x'),
        Choice('a', 'resistor_eia96.multiplier_a'),
        Choice('b', 'resistor_eia96.multiplier_b'),
        Choice('c', 'resistor_eia96.multiplier_c'),
        Choice('d', 'resistor_eia96.multiplier_d'),
        Choice('e', 'resistor_eia96.multiplier_e'),
        Choice('f', 'resistor_eia96.multiplier_f'),
      ]),
      defaultValue: 'a',
    ),
  ]),
  keywords: ['resistor_eia96.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'EEPower',
      title: 'Resistor SMD code',
      sourceUrl: 'https://eepower.com/resistor-guide/resistor-standards-and-codes/resistor-smd-code/',
    ),
  ],
);
