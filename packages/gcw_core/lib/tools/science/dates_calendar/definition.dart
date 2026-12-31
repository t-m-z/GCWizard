/// Kalenderumrechnung: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const datesCalendarDefinition = ToolDefinition(
  id: 'dates_calendar',
  aliases: [ToolAlias('Calendar_dates_calendar')],
  titleKey: 'tool.dates_calendar',
  descriptionKey: 'dates_calendar.description',
  exampleKey: 'dates_calendar.example',
  category: 'science',
  groups: ['group.dates'],
  body: FormBody([
    FieldSpec(
      'calendar',
      'dates_calendar.calendar',
      ChoiceFieldKind([
        Choice('gregorian', 'dates_calendar.gregorian'),
        Choice('julian', 'dates_calendar.julian'),
        Choice('islamic', 'dates_calendar.islamic'),
        Choice('hebrew', 'dates_calendar.hebrew'),
        Choice('persian', 'dates_calendar.persian'),
        Choice('coptic', 'dates_calendar.coptic'),
        Choice('potrzebie', 'dates_calendar.potrzebie'),
        Choice('julian_date', 'dates_calendar.julian_date'),
        Choice('modified_julian_date', 'dates_calendar.modified_julian_date'),
        Choice('unix', 'dates_calendar.unix'),
        Choice('excel', 'dates_calendar.excel'),
      ]),
      defaultValue: 'gregorian',
    ),
    FieldSpec(
      'date',
      'dates_calendar.date',
      TextFieldKind(),
      defaultValue: '2000-01-01',
    ),
    FieldSpec(
      'correlation',
      'dates_calendar.correlation',
      ChoiceFieldKind([
        Choice('thompson', 'dates_calendar.thompson'),
        Choice('smiley', 'dates_calendar.smiley'),
        Choice('weitzel', 'dates_calendar.weitzel'),
      ]),
      defaultValue: 'thompson',
    ),
  ]),
  keywords: ['dates_calendar.keywords'],
  licenses: [
    ToolLicensePortedCode(
      author: 'Johannes Thomann',
      title: 'Kalenderumrechnung - Islamisch, Jüdisch, Koptisch, Persisch',
      privatePermission: ToolLicensePrivatePermission(
        medium: 'E-Mail',
        year: 2021,
        month: 5,
        day: 21,
      ),
      sourceUrl: 'https://web.archive.org/web/20240721214347/https://www.aoi.uzh.ch/de/islamwissenschaft/studium/tools/kalenderumrechnung.html',
    ),
  ],
);
