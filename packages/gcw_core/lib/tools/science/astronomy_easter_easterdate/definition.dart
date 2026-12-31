/// Ostersonntag eines Jahres: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const easterDateDefinition = ToolDefinition(
  id: 'astronomy_easter_easterdate',
  aliases: [ToolAlias('EasterDate_astronomy_easter_easterdate')],
  titleKey: 'tool.astronomy_easter_easterdate',
  descriptionKey: 'astronomy_easter_easterdate.description',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'year',
      'dates.year',
      IntegerFieldKind(min: 1583, max: 3042),
      defaultValue: 2000,
    ),
  ]),
  keywords: ['astronomy_easter_easterdate.keywords'],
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
