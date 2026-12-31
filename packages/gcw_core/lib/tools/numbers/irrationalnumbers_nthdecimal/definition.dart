/// Die n-te Nachkommastelle: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const irrationalNumbersNthDecimalDefinition = ToolDefinition(
  id: 'irrationalnumbers_nthdecimal',
  aliases: [
    ToolAlias('e_irrationalnumbers_nthdecimal', {'member': 'e'}),
    ToolAlias('ENthDecimal_irrationalnumbers_nthdecimal', {'member': 'e'}),
    ToolAlias('pau_irrationalnumbers_nthdecimal', {'member': 'pau'}),
    ToolAlias('PauNthDecimal_irrationalnumbers_nthdecimal', {'member': 'pau'}),
    ToolAlias('phi_irrationalnumbers_nthdecimal', {'member': 'phi'}),
    ToolAlias('PhiNthDecimal_irrationalnumbers_nthdecimal', {'member': 'phi'}),
    ToolAlias('pi_irrationalnumbers_nthdecimal', {'member': 'pi'}),
    ToolAlias('PiNthDecimal_irrationalnumbers_nthdecimal', {'member': 'pi'}),
    ToolAlias('silver_ration_irrationalnumbers_nthdecimal', {
      'member': 'silver_ratio',
    }),
    ToolAlias('SilverRatioNthDecimal_irrationalnumbers_nthdecimal', {
      'member': 'silver_ratio',
    }),
    ToolAlias('sqrt_2_irrationalnumbers_nthdecimal', {'member': 'sqrt_2'}),
    ToolAlias('SQRT2NthDecimal_irrationalnumbers_nthdecimal', {
      'member': 'sqrt_2',
    }),
    ToolAlias('sqrt_3_irrationalnumbers_nthdecimal', {'member': 'sqrt_3'}),
    ToolAlias('SQRT3NthDecimal_irrationalnumbers_nthdecimal', {
      'member': 'sqrt_3',
    }),
    ToolAlias('sqrt_5_irrationalnumbers_nthdecimal', {'member': 'sqrt_5'}),
    ToolAlias('SQRT5NthDecimal_irrationalnumbers_nthdecimal', {
      'member': 'sqrt_5',
    }),
    ToolAlias('tau_irrationalnumbers_nthdecimal', {'member': 'tau'}),
    ToolAlias('TauNthDecimal_irrationalnumbers_nthdecimal', {'member': 'tau'}),
  ],
  titleKey: 'tool.irrationalnumbers_nthdecimal',
  descriptionKey: 'irrationalnumbers_nthdecimal.description',
  category: 'numbers',
  body: FamilyBody(irrationalNumberMembers, [
    FieldSpec(
      'position',
      'irrationalnumbers_nthdecimal.position',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
  ]),
  keywords: ['irrationalnumbers_nthdecimal.keywords'],
  groups: ['group.numbers'],
  order: 60,
  licenses: irrationalNumberLicenses,
);
