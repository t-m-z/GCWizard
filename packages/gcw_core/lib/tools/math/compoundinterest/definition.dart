/// Zinsen und Zinseszinsen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const compoundInterestDefinition = ToolDefinition(
  id: 'compoundinterest',
  aliases: [ToolAlias('CompoundInterest_compoundinterest')],
  titleKey: 'tool.compoundinterest',
  descriptionKey: 'compoundinterest.description',
  category: 'math',
  body: FormBody([
    FieldSpec(
      'calculate',
      'compoundinterest.calculate',
      ChoiceFieldKind([
        Choice('final', 'compoundinterest.calculate_final'),
        Choice('initial', 'compoundinterest.calculate_initial'),
        Choice('rate', 'compoundinterest.calculate_rate'),
        Choice('years', 'compoundinterest.calculate_years'),
      ]),
      defaultValue: 'final',
    ),
    FieldSpec(
      'initial',
      'compoundinterest.initial',
      DecimalFieldKind(),
      defaultValue: 1000.0,
      when: ShowWhen('calculate', {'final', 'rate', 'years'}),
    ),
    FieldSpec(
      'final',
      'compoundinterest.final',
      DecimalFieldKind(),
      defaultValue: 2000.0,
      when: ShowWhen('calculate', {'initial', 'rate', 'years'}),
    ),
    FieldSpec(
      'rate',
      'compoundinterest.rate',
      DecimalFieldKind(),
      defaultValue: 5.0,
      when: ShowWhen('calculate', {'final', 'initial', 'years'}),
    ),
    FieldSpec(
      'years',
      'compoundinterest.years',
      DecimalFieldKind(),
      defaultValue: 10.0,
      when: ShowWhen('calculate', {'final', 'initial', 'rate'}),
    ),
    FieldSpec(
      'frequency',
      'compoundinterest.frequency',
      ChoiceFieldKind([
        Choice('yearly', 'compoundinterest.frequency_yearly'),
        Choice('quarterly', 'compoundinterest.frequency_quarterly'),
        Choice('monthly', 'compoundinterest.frequency_monthly'),
        Choice('weekly', 'compoundinterest.frequency_weekly'),
        Choice('daily360', 'compoundinterest.frequency_daily360'),
        Choice('daily365', 'compoundinterest.frequency_daily365'),
        Choice('none', 'compoundinterest.frequency_none'),
      ]),
      defaultValue: 'yearly',
    ),
  ]),
  keywords: ['compoundinterest.keywords'],
);
