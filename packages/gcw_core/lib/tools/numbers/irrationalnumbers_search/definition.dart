/// Ziffern in den Nachkommastellen suchen: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const irrationalNumbersSearchDefinition = ToolDefinition(
  id: 'irrationalnumbers_search',
  aliases: [
    ToolAlias('e_irrationalnumbers_search', {'member': 'e'}),
    ToolAlias('ESearch_irrationalnumbers_search', {'member': 'e'}),
    ToolAlias('pau_irrationalnumbers_search', {'member': 'pau'}),
    ToolAlias('PauSearch_irrationalnumbers_search', {'member': 'pau'}),
    ToolAlias('phi_irrationalnumbers_search', {'member': 'phi'}),
    ToolAlias('PhiSearch_irrationalnumbers_search', {'member': 'phi'}),
    ToolAlias('pi_irrationalnumbers_search', {'member': 'pi'}),
    ToolAlias('PiSearch_irrationalnumbers_search', {'member': 'pi'}),
    ToolAlias('silver_ration_irrationalnumbers_search', {
      'member': 'silver_ratio',
    }),
    ToolAlias('SilverRatioSearch_irrationalnumbers_search', {
      'member': 'silver_ratio',
    }),
    ToolAlias('sqrt_2_irrationalnumbers_search', {'member': 'sqrt_2'}),
    ToolAlias('SQRT2Search_irrationalnumbers_search', {'member': 'sqrt_2'}),
    ToolAlias('sqrt_3_irrationalnumbers_search', {'member': 'sqrt_3'}),
    ToolAlias('SQRT3Search_irrationalnumbers_search', {'member': 'sqrt_3'}),
    ToolAlias('sqrt_5_irrationalnumbers_search', {'member': 'sqrt_5'}),
    ToolAlias('SQRT5Search_irrationalnumbers_search', {'member': 'sqrt_5'}),
    ToolAlias('tau_irrationalnumbers_search', {'member': 'tau'}),
    ToolAlias('TauSearch_irrationalnumbers_search', {'member': 'tau'}),
  ],
  titleKey: 'tool.irrationalnumbers_search',
  descriptionKey: 'irrationalnumbers_search.description',
  category: 'numbers',
  body: FamilyBody(irrationalNumberMembers, [
    FieldSpec(
      'digits',
      'irrationalnumbers_search.digits',
      TextFieldKind(),
      defaultValue: '',
    ),
    FieldSpec(
      'first',
      'irrationalnumbers_search.first',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
  ]),
  keywords: ['irrationalnumbers_search.keywords'],
  groups: ['group.numbers'],
  order: 80,
  licenses: irrationalNumberLicenses,
);
