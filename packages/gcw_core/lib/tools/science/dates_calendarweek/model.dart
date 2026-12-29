/// Kalenderwoche: geprüfte Eingabe.
library;

import '../../../domain/dates/dates.dart';

typedef DatesCalendarWeekModel = ({
  DateTime? date,
  int year,
  int week,
  WeekSystem system,
});
