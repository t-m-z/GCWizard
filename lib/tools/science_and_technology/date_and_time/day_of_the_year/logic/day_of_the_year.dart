import 'package:week_of_year/week_of_year.dart';

class DayOfTheYearOutput {
  final DateTime date;
  final int dayNumber;
  final int weekday;
  final int weekNumberIso;
  final int weekdayAlternate;
  final int weekNumberAlternate;

  DayOfTheYearOutput(
      this.date, this.dayNumber, this.weekday, this.weekdayAlternate, this.weekNumberIso, this.weekNumberAlternate);
}

DayOfTheYearOutput calculateDayInfos(int year, int day) {
  var date = DateTime(year, 1, day);

  return calculateDateInfos(date);
}

DayOfTheYearOutput calculateDateInfos(DateTime date) {
  return DayOfTheYearOutput(date, dayNumber(date), date.weekday, _weekdayAlternate(date.weekday), isoWeekOfYear(date),
      alternateWeekOfYear(date));
}

int _weekdayAlternate(int weekday) {
  weekday = (weekday + 1) % 7;
  return weekday == 0 ? 7 : weekday;
}

int isoWeekOfYear(DateTime date) {
  return date.weekOfYear;
}

/// Week 1 contains January 1st, every Sunday starts a new week.
int alternateWeekOfYear(DateTime date) {
  final jan1 = DateTime.utc(date.year);
  return (dayNumber(date) + jan1.weekday % 7 - 1) ~/ 7 + 1;
}

/// calc day in the year
int dayNumber(DateTime date) {
  // UTC, because days have 23 or 25 hours when daylight saving time changes
  return DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(date.year)).inDays + 1;
}
