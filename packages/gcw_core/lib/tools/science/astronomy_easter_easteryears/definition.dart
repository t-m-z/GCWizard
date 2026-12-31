/// Jahre, in denen Ostersonntag auf einen Tag fällt: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const easterYearsDefinition = ToolDefinition(
  id: 'astronomy_easter_easteryears',
  aliases: [ToolAlias('EasterYears_astronomy_easter_easteryears')],
  titleKey: 'tool.astronomy_easter_easteryears',
  descriptionKey: 'astronomy_easter_easteryears.description',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'month',
      'astronomy_easter_easteryears.month',
      ChoiceFieldKind([
        Choice('march', 'astronomy_easter_easteryears.month_march'),
        Choice('april', 'astronomy_easter_easteryears.month_april'),
      ]),
      defaultValue: 'march',
    ),
    FieldSpec(
      'day',
      'astronomy_easter_easteryears.day',
      IntegerFieldKind(min: 1, max: 31),
      defaultValue: 22,
    ),
  ]),
  keywords: ['astronomy_easter_easteryears.keywords'],
  licenses: [
    ToolLicenseOfflineBook(
      author: 'Jean Meeus',
      title: 'Astronomical Algorithms',
      isbn: '978-0943396613',
      publisher: 'Atlantic Books',
      year: 1998,
      month: 12,
    ),
  ],
);
