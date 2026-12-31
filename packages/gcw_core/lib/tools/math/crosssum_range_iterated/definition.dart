/// Zahlen eines Bereichs mit einer bestimmten iterierten Quersumme: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const crossSumRangeIteratedDefinition = ToolDefinition(
  id: 'crosssum_range_iterated',
  aliases: [ToolAlias('IteratedCrossSumRange_crosssum_range_iterated')],
  titleKey: 'tool.crosssum_range_iterated',
  descriptionKey: 'crosssum_range_iterated.description',
  category: 'math',
  groups: ['group.cross_sums'],
  body: FormBody([
    FieldSpec(
      'expected',
      'crosssum_range.expected',
      IntegerFieldKind(min: -9, max: 9),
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
  keywords: ['crosssum_range_iterated.keywords'],
);
