/// Häufigkeiten der iterierten Quersummen eines Bereichs: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const crossSumRangeIteratedFrequencyDefinition = ToolDefinition(
  id: 'crosssum_range_iterated_frequency',
  aliases: [
    ToolAlias(
      'IteratedCrossSumRangeFrequency_crosssum_range_iterated_frequency',
    ),
  ],
  titleKey: 'tool.crosssum_range_iterated_frequency',
  descriptionKey: 'crosssum_range_iterated_frequency.description',
  category: 'math',
  groups: ['group.cross_sums'],
  body: FormBody([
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
    FieldSpec(
      'sort',
      'crosssum_range.sort',
      ChoiceFieldKind([
        Choice('cross_sum', 'crosssum_range.sort_cross_sum'),
        Choice('frequency', 'crosssum_range.sort_frequency'),
      ]),
      defaultValue: 'cross_sum',
    ),
  ]),
  keywords: ['crosssum_range_iterated_frequency.keywords'],
);
