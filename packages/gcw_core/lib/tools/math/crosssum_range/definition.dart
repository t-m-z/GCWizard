/// Zahlen eines Bereichs mit einer bestimmten Quersumme: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const crossSumRangeSearchDefinition = ToolDefinition(
  id: 'crosssum_range',
  aliases: [ToolAlias('CrossSumRange_crosssum_range')],
  titleKey: 'tool.crosssum_range',
  descriptionKey: 'crosssum_range.description',
  category: 'math',
  groups: ['group.cross_sums'],
  body: FormBody([
    FieldSpec(
      'expected',
      'crosssum_range.expected',
      IntegerFieldKind(min: -9007199254740991, max: 9007199254740991),
      defaultValue: 1,
    ),
    FieldSpec(
      'start',
      'crosssum_range.start',
      IntegerFieldKind(min: -9007199254740991, max: 9007199254740991),
      defaultValue: 0,
    ),
    FieldSpec(
      'end',
      'crosssum_range.end',
      IntegerFieldKind(min: -9007199254740991, max: 9007199254740991),
      defaultValue: 100,
    ),
  ]),
  keywords: ['crosssum_range.keywords'],
);
