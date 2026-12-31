/// Nachkommastellen ab einer Stelle: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';
import 'members_data.dart';

const irrationalNumbersDecimalRangeDefinition = ToolDefinition(
  id: 'irrationalnumbers_decimalrange',
  aliases: [
    ToolAlias('e_irrationalnumbers_decimalrange', {'member': 'e'}),
    ToolAlias('EDecimalRange_irrationalnumbers_decimalrange', {'member': 'e'}),
    ToolAlias('pau_irrationalnumbers_decimalrange', {'member': 'pau'}),
    ToolAlias('PauDecimalRange_irrationalnumbers_decimalrange', {
      'member': 'pau',
    }),
    ToolAlias('phi_irrationalnumbers_decimalrange', {'member': 'phi'}),
    ToolAlias('PhiDecimalRange_irrationalnumbers_decimalrange', {
      'member': 'phi',
    }),
    ToolAlias('pi_irrationalnumbers_decimalrange', {'member': 'pi'}),
    ToolAlias('PiDecimalRange_irrationalnumbers_decimalrange', {
      'member': 'pi',
    }),
    ToolAlias('silver_ration_irrationalnumbers_decimalrange', {
      'member': 'silver_ratio',
    }),
    ToolAlias('SilverRatioDecimalRange_irrationalnumbers_decimalrange', {
      'member': 'silver_ratio',
    }),
    ToolAlias('sqrt_2_irrationalnumbers_decimalrange', {'member': 'sqrt_2'}),
    ToolAlias('SQRT2DecimalRange_irrationalnumbers_decimalrange', {
      'member': 'sqrt_2',
    }),
    ToolAlias('sqrt_3_irrationalnumbers_decimalrange', {'member': 'sqrt_3'}),
    ToolAlias('SQRT3DecimalRange_irrationalnumbers_decimalrange', {
      'member': 'sqrt_3',
    }),
    ToolAlias('sqrt_5_irrationalnumbers_decimalrange', {'member': 'sqrt_5'}),
    ToolAlias('SQRT5DecimalRange_irrationalnumbers_decimalrange', {
      'member': 'sqrt_5',
    }),
    ToolAlias('tau_irrationalnumbers_decimalrange', {'member': 'tau'}),
    ToolAlias('TauDecimalRange_irrationalnumbers_decimalrange', {
      'member': 'tau',
    }),
  ],
  titleKey: 'tool.irrationalnumbers_decimalrange',
  descriptionKey: 'irrationalnumbers_decimalrange.description',
  category: 'numbers',
  body: FamilyBody(irrationalNumberMembers, [
    FieldSpec(
      'start',
      'irrationalnumbers_decimalrange.start',
      IntegerFieldKind(min: 1),
      defaultValue: 1,
    ),
    // Eine Million Ziffern auf einmal bringt den Browser zum Absturz.
    FieldSpec(
      'length',
      'irrationalnumbers_decimalrange.length',
      IntegerFieldKind(min: -100000, max: 100000),
      defaultValue: 1,
    ),
  ]),
  keywords: ['irrationalnumbers_decimalrange.keywords'],
  groups: ['group.numbers'],
  order: 70,
  licenses: irrationalNumberLicenses,
);
